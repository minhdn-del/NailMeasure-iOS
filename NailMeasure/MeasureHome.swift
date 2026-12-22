import SwiftUI

extension Color {
    static let nailMint = Color(red:0.39,green:0.95,blue:0.75)
    static let nailInk = Color(white:0.032)
}

extension NailTarget {
    var title: String { "Ngón " + fingerNames[finger].lowercased() + (hand == 0 ? " trái" : " phải") }
}

private enum MeasureMode: Identifiable {
    case video(NailTarget?)
    case photo
    var id: Int {
        switch self {
        case .photo: return -2
        case .video(let target): return target?.id ?? -1
        }
    }
}

struct MeasureHome: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var log = Logbook()
    @State private var mode: MeasureMode?
    @State private var choose = false
    @State private var selection: NailTarget?
    @State private var history = false

    var body: some View {
        #if targetEnvironment(simulator)
        if CommandLine.arguments.contains("--guide") || CommandLine.arguments.contains("--fixture") {
            Home(log:log).tint(Color(red:0.02,green:0.46,blue:0.40))
        } else if CommandLine.arguments.contains("--results") {
            SimulatorCheck.results()
        } else if CommandLine.arguments.contains("--large-type") {
            ScanPreviewTest(step:1).environment(\.dynamicTypeSize,.accessibility2)
        } else if let test = CommandLine.arguments.firstIndex(of:"--scan"),
                  CommandLine.arguments.indices.contains(test+1) {
            ScanPreviewTest(step:Int(CommandLine.arguments[test+1]) ?? 0)
        } else {
            landing
        }
        #else
        landing
        #endif
    }

    private var landing: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing:20) {
                        Spacer(minLength:10)
                        ZStack {
                            ScanRing(coverage:AngleCoverage(front:1,left:1,right:0))
                            Image(systemName:"hand.raised")
                                .resizable().scaledToFit().padding(38)
                                .foregroundStyle(.white).accessibilityHidden(true)
                        }
                        .frame(width:152,height:152)
                        VStack(spacing:12) {
                            Text("Đo móng").font(.largeTitle.bold())
                            Text("Đưa từng móng vào vòng rồi lăn nhẹ sang hai bên. Máy tự lưu khi đủ dữ liệu.")
                                .font(.body).foregroundStyle(.secondary).frame(maxWidth:325)
                        }
                        Spacer(minLength:12)
                        VStack(spacing:10) {
                            Button { mode = .video(nil) } label: {
                                Label("Quét 10 móng",systemImage:"viewfinder")
                                    .font(.headline).frame(maxWidth:.infinity,minHeight:54)
                                    .background(Color.nailMint,in:Capsule()).foregroundStyle(.black)
                            }.buttonStyle(.plain)
                            Button { choose = true } label: {
                                Text("Quét một móng").font(.headline)
                                    .frame(maxWidth:.infinity,minHeight:48).contentShape(Rectangle())
                            }
                            Button { mode = .photo } label: {
                                Label("Đo bằng ảnh",systemImage:"camera").frame(minHeight:48)
                                    .contentShape(Rectangle())
                            }.foregroundStyle(.secondary)
                        }
                        Text("Đo ngang thẳng và chiều dài. Video được xử lý trên iPhone và không lưu lại.")
                            .font(.footnote).foregroundStyle(.secondary).frame(maxWidth:320)
                    }
                    .multilineTextAlignment(.center).padding(.horizontal,26).padding(.bottom,20)
                    .frame(maxWidth:.infinity,minHeight:proxy.size.height)
                }.scrollBounceBehavior(.basedOnSize)
            }
            .background(Color.nailInk.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement:.topBarLeading) {
                    Button("Đóng") { dismiss() }
                }
                ToolbarItem(placement:.topBarTrailing) {
                    Button { history = true } label: {
                        Label("Lịch sử đo",systemImage:"clock.arrow.circlepath")
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented:$history) { History(log:log) }
            .sheet(isPresented:$choose,onDismiss:{
                if let selection { mode = .video(selection) }
                selection = nil
            }) {
                NavigationStack {
                    List {
                        ForEach(0..<2,id:\.self) { side in
                            Section(side == 0 ? "Tay trái" : "Tay phải") {
                                ForEach(NailTarget.all.filter { $0.hand == side }) { target in
                                    Button {
                                        selection = target
                                        choose = false
                                    } label: {
                                        HStack {
                                            Text(target.title)
                                            Spacer()
                                            Image(systemName:"viewfinder").foregroundStyle(Color.nailMint)
                                        }.frame(minHeight:40).contentShape(Rectangle())
                                    }.buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .navigationTitle("Chọn móng").navigationBarTitleDisplayMode(.inline)
                    .toolbar { Button("Đóng") { choose = false } }
                }.presentationDragIndicator(.visible)
            }
            .fullScreenCover(item:$mode) { item in
                switch item {
                case .video(let digit):
                    ScanRun(log:log,single:digit).preferredColorScheme(.dark).tint(.nailMint)
                case .photo:
                    Home(log:log).tint(Color(red:0.02,green:0.46,blue:0.40))
                }
            }
        }
        .preferredColorScheme(.dark).tint(.nailMint)
    }
}
