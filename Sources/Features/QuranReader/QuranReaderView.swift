import SwiftUI

private struct SurahInfo: Identifiable {
    let number: Int
    let name: String
    let verses: Int
    var id: Int { number }
}

struct QuranReaderView: View {
    @State private var searchText = ""
    @State private var loadError: String?
    @AppStorage("mushafi.quran.lastSurah") private var lastSurah = 1
    @AppStorage("mushafi.quran.lastAyah") private var lastAyah = 1

    private let surahs = Array(zip(
        ["الفاتحة","البقرة","آل عمران","النساء","المائدة","الأنعام","الأعراف","الأنفال","التوبة","يونس","هود","يوسف","الرعد","إبراهيم","الحجر","النحل","الإسراء","الكهف","مريم","طه","الأنبياء","الحج","المؤمنون","النور","الفرقان","الشعراء","النمل","القصص","العنكبوت","الروم","لقمان","السجدة","الأحزاب","سبأ","فاطر","يس","الصافات","ص","الزمر","غافر","فصلت","الشورى","الزخرف","الدخان","الجاثية","الأحقاف","محمد","الفتح","الحجرات","ق","الذاريات","الطور","النجم","القمر","الرحمن","الواقعة","الحديد","المجادلة","الحشر","الممتحنة","الصف","الجمعة","المنافقون","التغابن","الطلاق","التحريم","الملك","القلم","الحاقة","المعارج","نوح","الجن","المزمل","المدثر","القيامة","الإنسان","المرسلات","النبأ","النازعات","عبس","التكوير","الانفطار","المطففين","الانشقاق","البروج","الطارق","الأعلى","الغاشية","الفجر","البلد","الشمس","الليل","الضحى","الشرح","التين","العلق","القدر","البينة","الزلزلة","العاديات","القارعة","التكاثر","العصر","الهمزة","الفيل","قريش","الماعون","الكوثر","الكافرون","النصر","المسد","الإخلاص","الفلق","الناس"],
        [7,286,200,176,120,165,206,75,129,109,123,111,43,52,99,128,111,110,98,135,112,78,118,64,77,227,93,88,69,60,34,30,73,54,45,83,182,88,75,85,54,53,89,59,37,35,38,29,18,45,60,49,62,55,78,96,29,22,24,13,14,11,11,18,12,12,30,52,52,44,28,28,20,56,40,31,50,40,46,42,29,19,36,25,22,17,19,26,30,20,15,21,11,8,8,19,5,8,8,11,11,8,3,9,5,4,7,3,6,3,5,4,5,6,3,4,5,6]
    ).enumerated().map { SurahInfo(number: $0.offset + 1, name: $0.element.0, verses: $0.element.1) })

    private var filteredSurahs: [SurahInfo] {
        guard !searchText.isEmpty else { return surahs }
        return surahs.filter { $0.name.localizedCaseInsensitiveContains(searchText) || "\($0.number)" == searchText }
    }

    var body: some View {
        List {
            Section {
                if let surah = surahs.first(where: { $0.number == lastSurah }) {
                    NavigationLink {
                        SurahReaderView(surah: surah, startAt: lastAyah)
                    } label: {
                        VStack(alignment: .trailing, spacing: 5) {
                            Label("متابعة القراءة", systemImage: "bookmark.fill")
                                .font(.headline)
                            Text("سورة \(surah.name) • الآية \(lastAyah)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.vertical, 5)
                    }
                }
            }
            Section("السور") {
                ForEach(filteredSurahs) { surah in
                    NavigationLink {
                        SurahReaderView(surah: surah, startAt: 1)
                    } label: {
                        HStack {
                            Text("\(surah.verses) آية")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            VStack(alignment: .trailing, spacing: 3) {
                                Text(surah.name).font(.headline)
                                Text("السورة \(surah.number)")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Text("\(surah.number)")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundStyle(MushafiTheme.forest)
                                .frame(width: 34, height: 34)
                                .background(MushafiTheme.gold.opacity(0.22), in: Circle())
                        }
                        .padding(.vertical, 3)
                    }
                }
            }
            Section {
                VStack(alignment: .trailing, spacing: 6) {
                    Text("مصدر النص").font(.caption.bold())
                    Text("النص العثماني من مشروع Tanzil، محفوظ داخل التطبيق للقراءة دون إنترنت. يُعرض النص كما ورد في المصدر دون تعديل.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Link("Tanzil.net — الترخيص والتحديثات", destination: URL(string: "https://tanzil.net/docs/Text_License")!)
                        .font(.caption2)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .searchable(text: $searchText, prompt: "ابحث عن سورة")
        .navigationTitle("القرآن الكريم")
        .environment(\.layoutDirection, .rightToLeft)
        .overlay {
            if let loadError {
                ContentUnavailableView("تعذر تحميل نص القرآن", systemImage: "book.closed", description: Text(loadError))
            }
        }
    }
}

private struct SurahReaderView: View {
    let surah: SurahInfo
    let startAt: Int
    @AppStorage("mushafi.quran.lastSurah") private var lastSurah = 1
    @AppStorage("mushafi.quran.lastAyah") private var lastAyah = 1
    @State private var verses: [String] = []
    @State private var loadError: String?

    private var memorizedCount: Int {
        (1...surah.verses).filter { UserDefaults.standard.bool(forKey: memorizedKey($0)) }.count
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 14) {
                    VStack(spacing: 6) {
                        Text("سُورَةُ \(surah.name)")
                            .font(.system(size: 29, weight: .semibold, design: .serif))
                        Text("الآيات المحفوظة: \(memorizedCount) من \(surah.verses)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        ProgressView(value: Double(memorizedCount), total: Double(surah.verses))
                            .tint(MushafiTheme.forest)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity)
                    .background(MushafiTheme.gold.opacity(0.15), in: RoundedRectangle(cornerRadius: 18))

                    if let loadError {
                        Text(loadError).foregroundStyle(.red)
                    } else {
                        ForEach(Array(verses.enumerated()), id: \.offset) { index, text in
                            verseCard(number: index + 1, text: text)
                                .id(index + 1)
                        }
                    }
                }
                .padding(16)
            }
            .background(MushafiTheme.paper.ignoresSafeArea())
            .onAppear {
                loadVerses()
                lastSurah = surah.number
                lastAyah = startAt
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    proxy.scrollTo(startAt, anchor: .top)
                }
            }
        }
        .navigationTitle(surah.name)
        .environment(\.layoutDirection, .rightToLeft)
    }

    private func verseCard(number: Int, text: String) -> some View {
        let saved = UserDefaults.standard.bool(forKey: memorizedKey(number))
        return VStack(alignment: .trailing, spacing: 12) {
            Text(text)
                .font(.system(size: 25, weight: .regular, design: .serif))
                .lineSpacing(12)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .foregroundStyle(.primary)
            HStack {
                Button {
                    UserDefaults.standard.set(!saved, forKey: memorizedKey(number))
                    lastSurah = surah.number
                    lastAyah = number
                } label: {
                    Label(saved ? "تم الحفظ" : "علّمتها للحفظ", systemImage: saved ? "checkmark.circle.fill" : "bookmark")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(saved ? MushafiTheme.forest : .secondary)
                }
                Spacer()
                Text("﴿\(number)﴾")
                    .font(.system(.caption, design: .serif).weight(.semibold))
                    .foregroundStyle(MushafiTheme.forest)
                    .padding(7)
                    .background(MushafiTheme.gold.opacity(0.22), in: Circle())
            }
        }
        .padding(16)
        .background(.white, in: RoundedRectangle(cornerRadius: 16))
    }

    private func memorizedKey(_ number: Int) -> String {
        "mushafi.quran.memorized.\(surah.number).\(number)"
    }

    private func loadVerses() {
        guard let url = Bundle.main.url(forResource: "tanzil-uthmani-1.1", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else {
            loadError = "ملف النص المحلي غير موجود داخل التطبيق."
            return
        }
        let allVerses = text.components(separatedBy: .newlines)
            .filter { !$0.isEmpty && !$0.hasPrefix("#") }
        guard allVerses.count == 6236 else {
            loadError = "تعذر التحقق من عدد آيات النص المحلي."
            return
        }
        let start = (1..<surah.number).reduce(0) { $0 + (surahsVerseCounts[$1 - 1]) }
        let end = start + surah.verses
        guard end <= allVerses.count else {
            loadError = "بيانات السورة غير مكتملة."
            return
        }
        verses = Array(allVerses[start..<end])
    }

    private var surahsVerseCounts: [Int] {
        [7,286,200,176,120,165,206,75,129,109,123,111,43,52,99,128,111,110,98,135,112,78,118,64,77,227,93,88,69,60,34,30,73,54,45,83,182,88,75,85,54,53,89,59,37,35,38,29,18,45,60,49,62,55,78,96,29,22,24,13,14,11,11,18,12,12,30,52,52,44,28,28,20,56,40,31,50,40,46,42,29,19,36,25,22,17,19,26,30,20,15,21,11,8,8,19,5,8,8,11,11,8,3,9,5,4,7,3,6,3,5,4,5,6,3,4,5,6]
    }
}
