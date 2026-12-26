import SwiftUI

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
    @State private var digit = NailTarget(hand: 0, finger: 1)
    @State private var selection: NailTarget?
    @State private var history = false

    var body: some View {
        #if targetEnvironment(simulator)
        if CommandLine.arguments.contains("--guide") || CommandLine.arguments.contains("--fixture") {
            Home(log:log).preferredColorScheme(.dark).tint(.nailMint)
        } else if CommandLine.arguments.contains("--results") {
            SimulatorCheck.results()
        } else if CommandLine.arguments.contains("--review") {
            SimulatorCheck.review()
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
                    VStack(spacing: 16) {
                        Spacer(minLength: 4)
                        Manicure(hand: digit.hand, fingers: [digit.finger])
                            .frame(height: min(226, max(144, proxy.size.height*0.30)))
                            .accessibilityHidden(true)
                        VStack(spacing: 8) {
                            Text("Đo bằng camera").font(.title.weight(.semibold))
                            Text("Chọn ngón rồi làm theo ba bước trên màn hình. Máy tự chụp.")
                                .foregroundStyle(.secondary).frame(maxWidth: 340)
                        }
                        Spacer(minLength: 4)
                        Button { choose = true } label: {
                            Label("Quét một móng", systemImage: "hand.tap")
                        }.buttonStyle(StudioButton()).accessibilityIdentifier("chooseNail")
                        Button { mode = .video(nil) } label: {
                            Label("Quét 10 móng", systemImage: "viewfinder")
                        }.buttonStyle(QuietButton())
                        Button { mode = .photo } label: {
                            Label("Đo bằng ảnh", systemImage: "camera").frame(minHeight: 44)
                        }
                        Text("Cần iPhone có LiDAR. Ảnh và video được xử lý trên máy, chỉ lưu số đo.")
                            .font(.footnote).foregroundStyle(.secondary).frame(maxWidth: 332)
                    }
                    .multilineTextAlignment(.center).padding(.horizontal,26).padding(.bottom,20)
                    .frame(maxWidth:.infinity,minHeight:proxy.size.height)
                }.scrollBounceBehavior(.basedOnSize)
            }
            .background(StudioBackground())
            .toolbar {
                ToolbarItem(placement:.topBarLeading) {
                    Button("Đóng") { dismiss() }.accessibilityIdentifier("closeCameraMenu")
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
                    FingerPicker(digit: $digit) {
                        selection = digit
                        choose = false
                    }
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Hủy") { choose = false }.accessibilityIdentifier("cancelPicker")
                        }
                    }
                }.presentationDragIndicator(.visible)
            }
            .fullScreenCover(item:$mode) { item in
                switch item {
                case .video(let digit):
                    ScanRun(log:log,single:digit).preferredColorScheme(.dark).tint(.nailMint)
                case .photo:
                    Home(log:log).preferredColorScheme(.dark).tint(.nailMint)
                }
            }
        }
        .preferredColorScheme(.dark).tint(.nailMint)
    }
}
