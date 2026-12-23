import {Client} from '@modelcontextprotocol/sdk/client/index.js';
import {StdioClientTransport} from '@modelcontextprotocol/sdk/client/stdio.js';
import {execFileSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import assert from 'node:assert/strict';
import path from 'node:path';
const [app,head]=process.argv.slice(2);
const tree=execFileSync('git',['-C',app,'ls-tree','-rz',head],{encoding:'utf8',windowsHide:true});
const expected=new Map(tree.split('\0').filter(Boolean).map(s=>[s.split('\t')[1],s.slice(12,52)]));
const c=new Client({name:'handoff-check',version:'1.0.0'},{capabilities:{}});
const trans=new StdioClientTransport({command:process.execPath,args:[path.resolve('nailmeasure-ci.mjs'),app,head],cwd:app,stderr:'pipe'});
try{
  await c.connect(trans);
  const {tools}=await c.listTools();
  console.log('MCP',tools.map(t=>t.name).join(','));
  assert.equal(tools.length,6);
  assert(tools.every(t=>t.annotations.readOnlyHint&&!t.annotations.destructiveHint));
  const call=async(name,input={},deny=false)=>{
    const result=await c.callTool({name,arguments:input});
    const data=JSON.parse(result.content[0].text);
    assert.equal(!!result.isError,deny,JSON.stringify([name,input,data.code]));
    if(result.content[1]?.type==='image')data.image=Buffer.from(result.content[1].data,'base64');
    return data;
  };
  const projectId='nailmeasure-ios';
  const summary=await call('bridge_status');
  assert.equal(summary.projects[0].id,projectId);
  assert.equal(summary.revision,head);
  const status=await call('source_changes',{projectId});
  console.log(status);
  assert.equal(status.head,head);
  assert.equal(status.revision,head);
  for(const arg of [{projectId:'unrelated',path:'CLAUDE.md'},{path:'.git'},{path:'../src/source.mjs'},{path:'.env'},{path:'D:/secret.txt'},{path:'build/key.pem'},{path:'Tools/__pycache__/a.pyc'}]){
    await call('read_source_file',arg,true)
  }
  await call('read_ci_run',{runId:'text'},true);
  assert((await call('search_source',{query:'struct CaptureHold',pathPrefix:'NailMeasure',limit:3})).hits.some(h=>h.path==='NailMeasure/Guidance.swift'));
  let pages=0,docs=0,images=0,models=0;
  const enumerate=async(path)=>{
    let files=[],offset=0;
    do{
      const page=await call('list_source_files',{path,offset,limit:9});
      offset=page.nextOffset;
      for(const f of page.entries){
        const name=path?path+'/'+f.name:f.name;
        files.push(...(f.type==='directory'?await enumerate(name):[name]));
      }
    }while(offset!=null);
    return files;
  };
  const files=await enumerate('');
  assert.equal(files.length,expected.size);
  assert.equal(files.length,summary.fileCount);
  for(const file of files){
    let startLine=1,parts=[],raw=null;
    do{
      const page=await call('read_source_file',{projectId,path:file,startLine,maxLines:120});
      assert.equal(page.sha,expected.get(file),file);
      if(page.type==='png'){raw=page.image;images++;assert(raw?.length===page.bytes);break}
      if(page.type==='model'){assert.equal(page.sha256,'2d725922ab25929a432c0667c53f87bb81b3301d4be25a6634bd312aa288cda2');models++;break}
      parts.push(page.text);pages++;
      if(page.nextLine!==null)assert(page.nextLine>startLine);
      startLine=page.nextLine;
    }while(startLine!=null);
    if(file.endsWith('.mlmodel'))continue;
    if(!raw){raw=Buffer.from(parts.join('\n'));docs++}
    const actual=createHash('sha1').update('blob '+raw.length+'\0').update(raw).digest('hex');
    assert.equal(actual,expected.get(file),file);
  }
  console.log({files:files.length,pages,docs,images,models});
  for(const runId of [51278119979,51278119830,51278127528]){
    const r=await call('read_ci_run',{runId});
    assert.equal(r.head_sha,'fe07c44997d7eeedb45ca0231c393b4d5f8b9151');
    assert.equal(r.conclusion,'success');
    console.log(r.name,r.id,r.conclusion,r.head_sha.slice(0,8));
  }
  console.log('PASS')
} finally {await c.close()}
