// Read-only local MCP server. Only blobs from the operator-pinned public
// NailMeasure commit. No path-based disk reads, uploads, credentials or writes.
import {execFileSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import {isAbsolute} from 'node:path';
import {Server} from '@modelcontextprotocol/sdk/server/index.js';
import {StdioServerTransport} from '@modelcontextprotocol/sdk/server/stdio.js';
import {ListToolsRequestSchema,CallToolRequestSchema} from '@modelcontextprotocol/sdk/types.js';
import {z} from 'zod';

const [root,revision]=process.argv.slice(2);
const id='nailmeasure-ios', repo='moc-sinh/NailMeasure-iOS', limit=48000;
if(!root || !isAbsolute(root) || !/^[0-9a-f]{40}$/.test(revision??'')) throw new Error('REPO_AND_FULL_SHA_REQUIRED');
const env={GIT_NO_REPLACE_OBJECTS:'1',GIT_OPTIONAL_LOCKS:'0',GIT_NO_LAZY_FETCH:'1',GIT_TERMINAL_PROMPT:'0'};
for(const k of ['PATH','Path','HOME','SystemRoot','WINDIR','TEMP','TMP'])if(process.env[k])env[k]=process.env[k];
const git=(args,input)=>execFileSync('git',['--no-optional-locks','-c','core.fsmonitor=false',
  '-c','core.hooksPath='+ (process.platform==='win32'?'NUL':'/dev/null'),'-C',root,...args],{
  input,env,windowsHide:true,timeout:12000,maxBuffer:16000000,stdio:['pipe','pipe','pipe']
});
const line=(...args)=>git(args).toString('utf8').trim();
if(!/^(?:https:\/\/github\.com\/|git@github\.com:)moc-sinh\/NailMeasure-iOS(?:\.git)?$/i.test(line('remote','get-url','origin'))
  || line('rev-parse',revision+'^{commit}')!==revision) throw new Error('UNEXPECTED_REPO');
const files=new Map();
for(const rec of git(['ls-tree','-rlz',revision]).toString('utf8').split('\0').filter(Boolean)){
  const m=/^100(?:644|755) blob ([a-f0-9]{40}) +(\d+)\t([^\t\n]+)$/.exec(rec);
  if(!m)throw new Error('UNSUPPORTED_TREE_ENTRY');
  const [,sha,n,path]=m;
  const type=path.endsWith('.png')?'png':path==='NailMeasure/NailMask.mlmodel'?'model':'text';
  files.set(path,{path,sha,bytes:Number(n),type});
}
if(!files.has('CLAUDE.md')||!files.has('project.yml'))throw new Error('HANDOFF_NOT_FOUND');
const docs=[...files.values()].filter(f=>f.type==='text');
const data=git(['cat-file','--batch'],docs.map(f=>f.sha+'\n').join(''));
let offset=0;
for(const f of docs){
  const end=data.indexOf(10,offset);
  if(data.toString('ascii',offset,end)!==f.sha+' blob '+f.bytes)throw new Error('BAD_OBJECT');
  f.lines=new TextDecoder('utf-8',{fatal:true}).decode(data.subarray(end+1,end+1+f.bytes)).split('\n');
  offset=end+f.bytes+2;
}
const args = fields=>z.object({projectId:z.literal(id).default(id),...fields}).strict();
const subpath = z.string().max(1024).default('');
const int = (min,max,value)=>z.number().int().min(min).max(max).default(value);
const status=()=>({projectId:id,repo,revision,branch:line('branch','--show-current'),head:line('rev-parse','HEAD'),
  dirty:Boolean(line('status','--porcelain=v1','--untracked-files=normal')),note:'Files served from revision only. Compare checkout head separately.'});
const prefix=p=>p?p+'/':'';
function list({path,offset,limit}){
  const items=new Map();
  for(const f of files.values()){
    if(!f.path.startsWith(prefix(path)))continue;
    const parts=f.path.slice(prefix(path).length).split('/');
    items.set(parts[0],parts.length>1?{name:parts[0],type:'directory'}:{name:parts[0],type:f.type,bytes:f.bytes});
  }
  if(!items.size)throw new Error('NOT_IN_SNAPSHOT');
  return {projectId:id,revision,path,entries:[...items.values()].slice(offset,offset+limit),total:items.size,
    nextOffset:offset+limit<items.size?offset+limit:null};
}
function read({path,startLine,maxLines}){
  const f=files.get(path);
  if(!f)throw new Error('NOT_IN_SNAPSHOT');
  const meta={projectId:id,revision,path,sha:f.sha,bytes:f.bytes,type:f.type,
    url:'https://github.com/'+repo+'/blob/'+revision+'/'+path};
  if(f.type==='text'){
    const last=Math.min(f.lines.length,startLine-1+maxLines);
    return {...meta,startLine,totalLines:f.lines.length,nextLine:last<f.lines.length?last+1:null,
            text:f.lines.slice(startLine-1,last).join('\n')};
  }
  const binary=git(['cat-file','blob',f.sha]);
  meta.sha256=createHash('sha256').update(binary).digest('hex');
  if(f.type==='png' && f.bytes<3500000 && binary.subarray(0,8).toString('hex')==='89504e470d0a1a0a'){
    return {content:[{type:'text',text:JSON.stringify(meta)},{type:'image',mimeType:'image/png',data:binary.toString('base64')}]};
  }
  return {...meta,note:'Use the original binary in the Git checkout or source ZIP.'};
}
function search({query,pathPrefix,limit}){
  const q=query.toLowerCase(),hits=[];
  let truncated=false;
  outer:for(const doc of docs){
    if(!doc.path.startsWith(prefix(pathPrefix))&&doc.path!==pathPrefix)continue;
    for(const [i,text] of doc.lines.entries()){
      if(!text.toLowerCase().includes(q))continue;
      if(hits.length===limit){truncated=true;break outer;}
      hits.push({path:doc.path,line:i+1,text:text.slice(0,500)});
    }
  }
  return {projectId:id,revision,hits,truncated};
}
async function ci({runId}) {
  const response=await fetch('https://api.github.com/repos/'+repo+'/actions/runs/'+runId,{
    headers:{Accept:'application/vnd.github+json','User-Agent':'NailMeasure-Read-Only'},
    redirect:'error',signal:AbortSignal.timeout(12000)
  });
  if(!response.ok) throw new Error('GITHUB_HTTP_'+response.status);
  const run=await response.json();
  if(run.repository?.full_name!==repo||run.id!==runId) throw new Error('RUN_MISMATCH');
  const {id,head_sha,head_branch,name,path,status,conclusion,run_attempt,created_at,updated_at,html_url}=run;
  return {id,head_sha,head_branch,name,path,status,conclusion,run_attempt,created_at,updated_at,html_url};
}
const defs = new Map([
  ['bridge_status',['Show the public project snapshot and entry document.',z.object({}).strict(),
    ()=>({name:'NailMeasure CI Bridge',readOnly:true,projects:[{id}],repo,revision,start:'CLAUDE.md',fileCount:files.size,
         source:'Pinned public Git objects only. No working files, other projects, credentials or sessions.'})]],
  ['source_changes',['Compare the pinned revision to the local checkout branch, HEAD and dirty flag.',args({}),status]],
  ['list_source_files',['List a directory at the pinned commit. Use slash paths and follow nextOffset.',args({path:subpath,offset:int(0,100000,0),limit:int(1,200,100)}),list]],
  ['read_source_file',['Read UTF-8, a PNG or model metadata. Start at CLAUDE.md, follow nextLine.',args({
    path:z.string().min(1).max(1024),startLine:int(1,1000000,1),maxLines:int(1,300,150)}),read]],
  ['search_source',['Search literal text in the pinned commit. Narrow pathPrefix when truncated.',args({
    query:z.string().min(1).max(200),pathPrefix:subpath,limit:int(1,50,20)}),search]],
  ['read_ci_run',['Look up a public GitHub Actions run of moc-sinh/NailMeasure-iOS. No dispatch.',
    args({runId:z.number().int().positive().max(Number.MAX_SAFE_INTEGER)}),ci]]
]);
const server=new Server({name:'nailmeasure-ci',version:'1.0.0'},{capabilities:{tools:{}}});
server.setRequestHandler(ListToolsRequestSchema,async()=>({tools:[...defs].map(([name,[description,schema]])=>{
  const inputSchema=z.toJSONSchema(schema);
  delete inputSchema.$schema;
  return {name,description,inputSchema,annotations:{readOnlyHint:true,destructiveHint:false,idempotentHint:true,openWorldHint:name==='read_ci_run'}};
})}));
const output=(body,isError=false)=>({isError,content:[{type:'text',text:JSON.stringify(body)}]});
server.setRequestHandler(CallToolRequestSchema,async({params})=>{
  const def=defs.get(params.name);
  const parsed=def?.[1].safeParse(params.arguments??{});
  if(!parsed?.success) return output({code:'INVALID_REQUEST'},true);
  try {
    const value=await def[2](parsed.data);
    if(params.name==='read_source_file' && value.content)return value;
    if(JSON.stringify(value).length>limit) return output({code:'REDUCE_PAGE',retry:'Keep startLine, reduce maxLines or limit.'},true);
    return output(value);
  } catch(error) {
    return output({code:/^[A-Z0-9_]+$/.test(error.message)?error.message:'READ_UNAVAILABLE'},true);
  }
});
await server.connect(new StdioServerTransport());
