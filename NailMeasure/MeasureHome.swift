import SwiftUI

extension Color {
    static let nailMint = Color(red:0.39,green:0.95,blue:0.75)
    static let nailInk = Color(red: 0.078, green: 0.051, blue: 0.084)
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
    @State private var digit = NailTarget(hand: 0, finger: 1)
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
                    VStack(spacing: 16) {
                        Spacer(minLength: 4)
                        Manicure(hand: digit.hand, fingers: [digit.finger])
                            .frame(height: min(226, max(144, proxy.size.height*0.30)))
                            .background(Circle().fill(Color.petal.opacity(0.06)))
                            .accessibilityHidden(true)
                        VStack(spacing: 8) {
                            Text("Đo bằng camera").font(.system(.largeTitle, design: .serif, weight: .semibold))
                            Text("Chọn móng trên hình bàn tay. Đưa móng được đánh dấu vào vòng rồi lăn nhẹ sang hai bên.")
                                .foregroundStyle(.secondary).frame(maxWidth: 340)
                        }
                        Spacer(minLength: 4)
                        Button { choose = true } label: {
                            Label("Quét một móng", systemImage: "hand.tap")
                        }.buttonStyle(StudioButton()).accessibilityIdentifier("chooseNail")
                        Button { mode = .video(nil) } label: {
                            Label("Quét 10 móng", systemImage: "viewfinder")
                                .font(.headline).frame(maxWidth: .infinity,minHeight: 52)
                                .background(Color.petal.opacity(0.10), in: Capsule())
                        }.buttonStyle(.plain).foregroundStyle(Color.petal)
                        Button { mode = .photo } label: {
                            Label("Đo bằng ảnh", systemImage: "camera").frame(minHeight: 44)
                        }.foregroundStyle(Color.petal)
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
                    Home(log:log).tint(Color(red:0.02,green:0.46,blue:0.40))
                }
            }
        }
        .preferredColorScheme(.dark).tint(.nailMint)
    }
}
