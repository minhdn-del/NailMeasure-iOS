import SwiftUI

func decimalMM(_ value: Double) -> String {
    String(format: "%.1f", value).replacingOccurrences(of: ".", with: ",")
}

extension Arch {
    var title: String {
        switch self {
        case .flat: return "Khá phẳng"
        case .normal: return "Cong tự nhiên"
        case .high: return "Vòm cao"
        }
    }
}

struct SizingFlow: View {
    @ObservedObject var service: PhysicalDisplayService
    let engine: NailSizingEngine
    @State var session: SizingSession
    @Environment(\.dismiss) private var dismiss
    @State private var slot = 0
    @State private var editing = false
    @State private var page = Page.measure
    @State private var finish = false
    @State private var saved = false
    @AppStorage("screen.ai.remember") private var remember = false
    @AppStorage("screen.ai.profile") private var profileData = Data()
    @AppStorage("screen.ai.enabled") private var assisted = true
    @State private var examples = [Int: PersonalFit.Sample]()
    private enum Page { case measure, arch, results }

    var body: some View {
        Group {
            if page == .measure {
                if let unit = session.display.pointsPerMM, service.display == session.display {
                    NailSizerScreen(service: service, mode: session.mode, slot: slot, unit: unit,
                        previous: session.latest(slot),
                        measured: Set(session.rows.filter { $0.screen != nil }.map(\.slot)),
                        cancel: close, back: back, engine: engine, record: record,
                        fit: PersonalFit(samples: examples.values.sorted { $0.target < $1.target }))
                } else {
                    VStack {
                        Text("Cấu hình màn hình đã thay đổi. Hãy bắt đầu lại.").multilineTextAlignment(.center)
                        Button("Đóng") { dismiss() }
                    }.padding()
                }
            } else {
                NavigationStack {
                    ZStack {
                        if page == .arch {
                            ArchPicker { arch in
                                session.choose(arch, engine: engine)
                                page = .results
                            }
                        } else {
                            SizingResults(session: session, saved: $saved, engine:engine, close: close, edit: session.mode.trial ? nil : edit,
                                change: { target, arch in
                                    session.choose(arch, target: target, engine: engine)
                                    saved = false
                                }, profile: { target, alpha in
                                    session.applyProfile(alpha, target: target, engine: engine)
                                    saved = false
                                }, setReference: { target, value in
                                    session.setReference(value, target: target)
                                    saved = false
                                })
                        }
                    }
                    .navigationTitle(page == .arch ? "Độ cong móng" : (session.mode.trial ? "Kết quả" : "Hồ sơ móng"))
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        if page == .arch {
                            ToolbarItem(placement: .topBarLeading) { Button("Quay lại") { page = .measure } }
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Đóng", action: close).accessibilityIdentifier("closeSizing")
                        }
                    }
                }
            }
        }
        .onChange(of: session.id, initial: true) { _, _ in
            guard assisted, remember, !session.mode.trial else { return }
            let savedSamples = PersonalFit.Profile.restore(profileData, display: session.display, engine: engine)
            examples = Dictionary(uniqueKeysWithValues: savedSamples.map { ($0.target, $0) })
        }
        .onChange(of: saved) { _, savedNow in
            guard savedNow, assisted, remember, !session.mode.trial else { return }
            // Remember what was confirmed today, and keep earlier fingers this session did not visit.
            var kept = examples.filter { $0.value.carried == true }
            for row in session.rows {
                if let width = row.screen { kept[row.target] = PersonalFit.Sample(target: row.target, width: width) }
            }
            let model = PersonalFit.Profile(display: session.display, revision: engine.revision,
                                            samples: kept.values.map { PersonalFit.Sample(target: $0.target, width: $0.width) })
            if let data = try? JSONEncoder().encode(model) { profileData = data }
        }
        .confirmationDialog("Thoát khi chưa lưu?", isPresented: $finish, titleVisibility: .visible) {
            Button("Thoát và bỏ kết quả", role: .destructive) { dismiss() }
            Button("Ở lại", role: .cancel) {}
        }
    }

    private func close() {
        if saved || session.attempts.isEmpty { dismiss() } else { finish = true }
    }
    private var back: (() -> Void)? {
        if editing { return { editing = false; page = .results } }
        guard !session.mode.trial, slot > 0 else { return nil }
        return { slot -= 1 }
    }
    private func edit(_ index: Int) {
        slot = index
        editing = true
        page = .measure
    }
    private func record(_ width: Double?, _ shift: Double, _ sideways: Bool, _ seconds: Double, _ eye: EyeReading,
                        _ sample: PersonalFit.Sample?, _ suggestion: Double?) {
        let target = session.mode.targets[slot]
        let prior = session.latest(slot)
        session.record(slot: slot, width: width, shift: shift, sideways: sideways, elapsed: seconds,
                       engine: engine, eye: eye, suggestion: suggestion)
        if !session.mode.trial, assisted {
            if let sample { examples[target] = sample }
            else if prior != nil && prior?.screen != width { examples[target] = nil }
        }
        saved = false
        if editing {
            editing = false
            page = .results
        } else if slot+1 < session.mode.targets.count {
            slot += 1
        } else {
            page = session.mode.trial || session.estimates.isEmpty ? .results : .arch
        }
    }
}

private struct ArchPicker: View {
    let choose: (Arch) -> Void
    @State private var selection = Arch.normal
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Nhìn từ đầu ngón tay").font(.title.bold())
                Text("Chọn vòm gần giống đa số móng. Ở kết quả, chọn Đo vòm để chụp riêng từng ngón.")
                    .foregroundStyle(.secondary).multilineTextAlignment(.center)
                ForEach(Arch.allCases, id: \.self) { arch in
                    Button { selection = arch } label: {
                        HStack(spacing: 16) {
                            Canvas { ctx, size in
                                var line = Path()
                                let top: CGFloat = arch == .flat ? 23 : (arch == .normal ? 0 : -20)
                                line.move(to: CGPoint(x: 4, y: 32))
                                line.addQuadCurve(to: CGPoint(x: 76, y: 32), control: CGPoint(x: 40, y: top))
                                ctx.stroke(line, with: .color(.nailMint), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                            }.frame(width: 80,height: 42)
                            Text(arch.title).font(.headline).foregroundStyle(.white)
                            Spacer()
                            Image(systemName: selection == arch ? "checkmark.circle.fill" : "circle")
                        }.padding().background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
                            .overlay(RoundedRectangle(cornerRadius: 20).stroke(selection == arch ? Color.nailMint : .clear))
                    }.accessibilityAddTraits(selection == arch ? .isSelected : [])
                }
                Button("Xem kết quả") { choose(selection) }.buttonStyle(MintButton()).accessibilityIdentifier("finishArch")
                Text("Hệ số vòm đang thử nghiệm. Chọn vòm khác có thể đổi mã size.")
                    .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }.padding(22)
        }
    }
}
