import SwiftUI

private struct Dhikr: Identifiable {
    let id: String
    let text: String
    let repetitions: Int
    let note: String
}

struct AzkarView: View {
    @AppStorage("mushafi.azkar.lastReset") private var lastReset = ""
    @State private var selectedGroup = "الصباح"
    @State private var counts: [String: Int] = [:]

    private let groups = ["الصباح", "المساء", "بعد الصلاة", "النوم"]

    private let items: [String: [Dhikr]] = [
        "الصباح": [
            Dhikr(id: "morning-1", text: "أصبحنا وأصبح الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.", repetitions: 1, note: "ذكر الصباح"),
            Dhikr(id: "morning-2", text: "رضيت بالله ربًا، وبالإسلام دينًا، وبمحمد ﷺ نبيًا.", repetitions: 3, note: "ثلاث مرات"),
            Dhikr(id: "morning-3", text: "بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم.", repetitions: 3, note: "ثلاث مرات"),
            Dhikr(id: "morning-4", text: "سبحان الله وبحمده.", repetitions: 100, note: "مئة مرة")
        ],
        "المساء": [
            Dhikr(id: "evening-1", text: "أمسينا وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.", repetitions: 1, note: "ذكر المساء"),
            Dhikr(id: "evening-2", text: "رضيت بالله ربًا، وبالإسلام دينًا، وبمحمد ﷺ نبيًا.", repetitions: 3, note: "ثلاث مرات"),
            Dhikr(id: "evening-3", text: "بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم.", repetitions: 3, note: "ثلاث مرات"),
            Dhikr(id: "evening-4", text: "سبحان الله وبحمده.", repetitions: 100, note: "مئة مرة")
        ],
        "بعد الصلاة": [
            Dhikr(id: "after-1", text: "أستغفر الله.", repetitions: 3, note: "ثلاث مرات"),
            Dhikr(id: "after-2", text: "اللهم أنت السلام ومنك السلام، تباركت يا ذا الجلال والإكرام.", repetitions: 1, note: "مرة واحدة"),
            Dhikr(id: "after-3", text: "سبحان الله.", repetitions: 33, note: "ثلاث وثلاثون مرة"),
            Dhikr(id: "after-4", text: "الحمد لله.", repetitions: 33, note: "ثلاث وثلاثون مرة"),
            Dhikr(id: "after-5", text: "الله أكبر.", repetitions: 33, note: "ثلاث وثلاثون مرة"),
            Dhikr(id: "after-6", text: "لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.", repetitions: 1, note: "تمام المئة")
        ],
        "النوم": [
            Dhikr(id: "sleep-1", text: "باسمك اللهم أموت وأحيا.", repetitions: 1, note: "مرة واحدة"),
            Dhikr(id: "sleep-2", text: "سبحان الله.", repetitions: 33, note: "ثلاث وثلاثون مرة"),
            Dhikr(id: "sleep-3", text: "الحمد لله.", repetitions: 33, note: "ثلاث وثلاثون مرة"),
            Dhikr(id: "sleep-4", text: "الله أكبر.", repetitions: 34, note: "أربع وثلاثون مرة")
        ]
    ]

    var body: some View {
        VStack(spacing: 0) {
            Picker("نوع الأذكار", selection: $selectedGroup) {
                ForEach(groups, id: \.self) { Text($0).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding()

            ScrollView {
                LazyVStack(spacing: 14) {
                    ForEach(items[selectedGroup] ?? []) { item in
                        dhikrCard(item)
                    }
                    Button(role: .destructive) {
                        resetCounts()
                    } label: {
                        Label("إعادة عدّاد هذه الصفحة", systemImage: "arrow.counterclockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.vertical, 12)
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
        }
        .background(MushafiTheme.paper.ignoresSafeArea())
        .navigationTitle("الأذكار")
        .environment(\.layoutDirection, .rightToLeft)
        .onAppear(perform: resetIfNewDay)
    }

    private func dhikrCard(_ item: Dhikr) -> some View {
        let count = counts[item.id] ?? 0
        return VStack(alignment: .trailing, spacing: 14) {
            Text(item.text)
                .font(.system(size: 20, weight: .medium, design: .serif))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .lineSpacing(8)
                .multilineTextAlignment(.trailing)

            HStack {
                Text(item.note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(count) / \(item.repetitions)")
                    .font(.system(.subheadline, design: .rounded).monospacedDigit().weight(.semibold))
                    .foregroundStyle(count >= item.repetitions ? MushafiTheme.forest : MushafiTheme.gold)
            }

            Button {
                if count < item.repetitions {
                    counts[item.id] = count + 1
                    UserDefaults.standard.set(count + 1, forKey: "mushafi.azkar.count.\(item.id)")
                }
            } label: {
                HStack {
                    Image(systemName: count >= item.repetitions ? "checkmark.circle.fill" : "plus.circle.fill")
                    Text(count >= item.repetitions ? "اكتمل الذكر" : "تسبيح")
                }
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(count >= item.repetitions ? MushafiTheme.forest : MushafiTheme.gold, in: RoundedRectangle(cornerRadius: 14))
            }
            .disabled(count >= item.repetitions)
        }
        .padding(18)
        .background(.white, in: RoundedRectangle(cornerRadius: 20))
    }

    private func resetIfNewDay() {
        let today = Calendar.current.startOfDay(for: Date()).formatted(.iso8601.year().month().day().dateSeparator(.dash))
        guard lastReset != today else {
            loadCounts()
            return
        }
        lastReset = today
        for group in items.values {
            for item in group {
                UserDefaults.standard.removeObject(forKey: "mushafi.azkar.count.\(item.id)")
            }
        }
        counts = [:]
    }

    private func loadCounts() {
        var loaded: [String: Int] = [:]
        for group in items.values {
            for item in group {
                loaded[item.id] = UserDefaults.standard.integer(forKey: "mushafi.azkar.count.\(item.id)")
            }
        }
        counts = loaded
    }

    private func resetCounts() {
        for item in items[selectedGroup] ?? [] {
            UserDefaults.standard.removeObject(forKey: "mushafi.azkar.count.\(item.id)")
            counts[item.id] = 0
        }
    }
}
