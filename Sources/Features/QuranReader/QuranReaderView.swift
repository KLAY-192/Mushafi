import SwiftUI

private struct MushafPageStart: Decodable, Identifiable {
    let page: Int
    let sura: Int
    let aya: Int
    var id: Int { page }

    static func load() -> [MushafPageStart] {
        var candidates: [URL] = []
        if let url = Bundle.main.url(forResource: "pages", withExtension: "json", subdirectory: "Quran") {
            candidates.append(url)
        }
        if let url = Bundle.main.url(forResource: "pages", withExtension: "json") {
            candidates.append(url)
        }
        if let root = Bundle.main.resourceURL,
           let enumerator = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) {
            for case let url as URL in enumerator where url.lastPathComponent == "pages.json" {
                candidates.append(url)
            }
        }
        for url in candidates {
            guard let data = try? Data(contentsOf: url),
                  let pages = try? JSONDecoder().decode([MushafPageStart].self, from: data),
                  pages.count == 604 else { continue }
            return pages
        }
        return []
    }
}

private struct SurahInfo: Identifiable {
    let number: Int
    let name: String
    let verses: Int
    var id: Int { number }
}

struct QuranReaderView: View {
    @State private var searchText = ""
    @State private var showFinder = false
    @State private var selectedPage = 1
    @State private var selectedSurahNumber = 1
    @AppStorage("mushafi.quran.lastSurah") private var lastSurah = 1
    @AppStorage("mushafi.quran.lastAyah") private var lastAyah = 1
    @AppStorage("mushafi.quran.lastPage") private var lastPage = 1

    private let pageStarts = MushafPageStart.load()

    private let surahs: [SurahInfo] = [
        SurahInfo(number: 1, name: "الفاتحة", verses: 7),
        SurahInfo(number: 2, name: "البقرة", verses: 286),
        SurahInfo(number: 3, name: "آل عمران", verses: 200),
        SurahInfo(number: 4, name: "النساء", verses: 176),
        SurahInfo(number: 5, name: "المائدة", verses: 120),
        SurahInfo(number: 6, name: "الأنعام", verses: 165),
        SurahInfo(number: 7, name: "الأعراف", verses: 206),
        SurahInfo(number: 8, name: "الأنفال", verses: 75),
        SurahInfo(number: 9, name: "التوبة", verses: 129),
        SurahInfo(number: 10, name: "يونس", verses: 109),
        SurahInfo(number: 11, name: "هود", verses: 123),
        SurahInfo(number: 12, name: "يوسف", verses: 111),
        SurahInfo(number: 13, name: "الرعد", verses: 43),
        SurahInfo(number: 14, name: "ابراهيم", verses: 52),
        SurahInfo(number: 15, name: "الحجر", verses: 99),
        SurahInfo(number: 16, name: "النحل", verses: 128),
        SurahInfo(number: 17, name: "الإسراء", verses: 111),
        SurahInfo(number: 18, name: "الكهف", verses: 110),
        SurahInfo(number: 19, name: "مريم", verses: 98),
        SurahInfo(number: 20, name: "طه", verses: 135),
        SurahInfo(number: 21, name: "الأنبياء", verses: 112),
        SurahInfo(number: 22, name: "الحج", verses: 78),
        SurahInfo(number: 23, name: "المؤمنون", verses: 118),
        SurahInfo(number: 24, name: "النور", verses: 64),
        SurahInfo(number: 25, name: "الفرقان", verses: 77),
        SurahInfo(number: 26, name: "الشعراء", verses: 227),
        SurahInfo(number: 27, name: "النمل", verses: 93),
        SurahInfo(number: 28, name: "القصص", verses: 88),
        SurahInfo(number: 29, name: "العنكبوت", verses: 69),
        SurahInfo(number: 30, name: "الروم", verses: 60),
        SurahInfo(number: 31, name: "لقمان", verses: 34),
        SurahInfo(number: 32, name: "السجدة", verses: 30),
        SurahInfo(number: 33, name: "الأحزاب", verses: 73),
        SurahInfo(number: 34, name: "سبإ", verses: 54),
        SurahInfo(number: 35, name: "فاطر", verses: 45),
        SurahInfo(number: 36, name: "يس", verses: 83),
        SurahInfo(number: 37, name: "الصافات", verses: 182),
        SurahInfo(number: 38, name: "ص", verses: 88),
        SurahInfo(number: 39, name: "الزمر", verses: 75),
        SurahInfo(number: 40, name: "غافر", verses: 85),
        SurahInfo(number: 41, name: "فصلت", verses: 54),
        SurahInfo(number: 42, name: "الشورى", verses: 53),
        SurahInfo(number: 43, name: "الزخرف", verses: 89),
        SurahInfo(number: 44, name: "الدخان", verses: 59),
        SurahInfo(number: 45, name: "الجاثية", verses: 37),
        SurahInfo(number: 46, name: "الأحقاف", verses: 35),
        SurahInfo(number: 47, name: "محمد", verses: 38),
        SurahInfo(number: 48, name: "الفتح", verses: 29),
        SurahInfo(number: 49, name: "الحجرات", verses: 18),
        SurahInfo(number: 50, name: "ق", verses: 45),
        SurahInfo(number: 51, name: "الذاريات", verses: 60),
        SurahInfo(number: 52, name: "الطور", verses: 49),
        SurahInfo(number: 53, name: "النجم", verses: 62),
        SurahInfo(number: 54, name: "القمر", verses: 55),
        SurahInfo(number: 55, name: "الرحمن", verses: 78),
        SurahInfo(number: 56, name: "الواقعة", verses: 96),
        SurahInfo(number: 57, name: "الحديد", verses: 29),
        SurahInfo(number: 58, name: "المجادلة", verses: 22),
        SurahInfo(number: 59, name: "الحشر", verses: 24),
        SurahInfo(number: 60, name: "الممتحنة", verses: 13),
        SurahInfo(number: 61, name: "الصف", verses: 14),
        SurahInfo(number: 62, name: "الجمعة", verses: 11),
        SurahInfo(number: 63, name: "المنافقون", verses: 11),
        SurahInfo(number: 64, name: "التغابن", verses: 18),
        SurahInfo(number: 65, name: "الطلاق", verses: 12),
        SurahInfo(number: 66, name: "التحريم", verses: 12),
        SurahInfo(number: 67, name: "الملك", verses: 30),
        SurahInfo(number: 68, name: "القلم", verses: 52),
        SurahInfo(number: 69, name: "الحاقة", verses: 52),
        SurahInfo(number: 70, name: "المعارج", verses: 44),
        SurahInfo(number: 71, name: "نوح", verses: 28),
        SurahInfo(number: 72, name: "الجن", verses: 28),
        SurahInfo(number: 73, name: "المزمل", verses: 20),
        SurahInfo(number: 74, name: "المدثر", verses: 56),
        SurahInfo(number: 75, name: "القيامة", verses: 40),
        SurahInfo(number: 76, name: "الانسان", verses: 31),
        SurahInfo(number: 77, name: "المرسلات", verses: 50),
        SurahInfo(number: 78, name: "النبإ", verses: 40),
        SurahInfo(number: 79, name: "النازعات", verses: 46),
        SurahInfo(number: 80, name: "عبس", verses: 42),
        SurahInfo(number: 81, name: "التكوير", verses: 29),
        SurahInfo(number: 82, name: "الإنفطار", verses: 19),
        SurahInfo(number: 83, name: "المطففين", verses: 36),
        SurahInfo(number: 84, name: "الإنشقاق", verses: 25),
        SurahInfo(number: 85, name: "البروج", verses: 22),
        SurahInfo(number: 86, name: "الطارق", verses: 17),
        SurahInfo(number: 87, name: "الأعلى", verses: 19),
        SurahInfo(number: 88, name: "الغاشية", verses: 26),
        SurahInfo(number: 89, name: "الفجر", verses: 30),
        SurahInfo(number: 90, name: "البلد", verses: 20),
        SurahInfo(number: 91, name: "الشمس", verses: 15),
        SurahInfo(number: 92, name: "الليل", verses: 21),
        SurahInfo(number: 93, name: "الضحى", verses: 11),
        SurahInfo(number: 94, name: "الشرح", verses: 8),
        SurahInfo(number: 95, name: "التين", verses: 8),
        SurahInfo(number: 96, name: "العلق", verses: 19),
        SurahInfo(number: 97, name: "القدر", verses: 5),
        SurahInfo(number: 98, name: "البينة", verses: 8),
        SurahInfo(number: 99, name: "الزلزلة", verses: 8),
        SurahInfo(number: 100, name: "العاديات", verses: 11),
        SurahInfo(number: 101, name: "القارعة", verses: 11),
        SurahInfo(number: 102, name: "التكاثر", verses: 8),
        SurahInfo(number: 103, name: "العصر", verses: 3),
        SurahInfo(number: 104, name: "الهمزة", verses: 9),
        SurahInfo(number: 105, name: "الفيل", verses: 5),
        SurahInfo(number: 106, name: "قريش", verses: 4),
        SurahInfo(number: 107, name: "الماعون", verses: 7),
        SurahInfo(number: 108, name: "الكوثر", verses: 3),
        SurahInfo(number: 109, name: "الكافرون", verses: 6),
        SurahInfo(number: 110, name: "النصر", verses: 3),
        SurahInfo(number: 111, name: "المسد", verses: 5),
        SurahInfo(number: 112, name: "الإخلاص", verses: 4),
        SurahInfo(number: 113, name: "الفلق", verses: 5),
        SurahInfo(number: 114, name: "الناس", verses: 6)
    ]

    private var filteredSurahs: [SurahInfo] {
        guard !searchText.isEmpty else { return surahs }
        return surahs.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) || "\($0.number)" == searchText
        }
    }

    var body: some View {
        List {
            searchSection
            continueSection
            surahsSection
            sourceSection
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(MushafiTheme.background.ignoresSafeArea())
        .tint(MushafiTheme.gold)
        .foregroundStyle(.white)
        .listRowBackground(MushafiTheme.surface)
        .searchable(text: $searchText, prompt: "ابحث عن سورة")
        .navigationTitle("القرآن الكريم")
        .toolbarBackground(MushafiTheme.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .sheet(isPresented: $showFinder) {
            finderSheet
        }
        .onAppear {
            selectedPage = min(max(lastPage, 1), 604)
            selectedSurahNumber = lastSurah
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    private var searchSection: some View {
        Section {
            Button {
                selectedPage = min(max(lastPage, 1), 604)
                selectedSurahNumber = lastSurah
                showFinder = true
            } label: {
                Label("بحث عن سورة أو صفحة", systemImage: "magnifyingglass")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.vertical, 7)
            }
        }
    }

    private var continueSection: some View {
        Section {
            if let surah = surahs.first(where: { $0.number == lastSurah }) {
                NavigationLink {
                    SurahReaderView(surah: surah, startAt: lastAyah, pageStarts: pageStarts)
                } label: {
                    VStack(alignment: .trailing, spacing: 5) {
                        Label("متابعة القراءة", systemImage: "bookmark.fill").font(.headline)
                        Text("سورة \\(surah.name) • الآية \\(lastAyah)")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.vertical, 5)
                }
            }
        }
    }

    private var surahsSection: some View {
        Section("السور") {
            ForEach(filteredSurahs) { surah in
                NavigationLink {
                    SurahReaderView(surah: surah, startAt: 1, pageStarts: pageStarts)
                } label: {
                    HStack {
                        Text("\\(surah.verses) آية")
                            .font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        VStack(alignment: .trailing, spacing: 3) {
                            Text(surah.name).font(.headline)
                            Text("السورة \\(surah.number)")
                                .font(.caption2).foregroundStyle(.secondary)
                        }
                        Text("\\(surah.number)")
                            .font(.system(.caption, design: .rounded).weight(.bold))
                            .foregroundStyle(MushafiTheme.gold)
                            .frame(width: 34, height: 34)
                            .background(MushafiTheme.gold.opacity(0.22), in: Circle())
                    }
                    .padding(.vertical, 3)
                }
            }
        }
    }

    private var sourceSection: some View {
        Section {
            VStack(alignment: .trailing, spacing: 6) {
                Text("مصدر النص").font(.caption.bold())
                Text("النص العثماني من مشروع Tanzil، محفوظ داخل التطبيق للقراءة دون إنترنت، دون تعديل.")
                    .font(.caption2).foregroundStyle(.secondary)
                Link("Tanzil.net — الترخيص والتحديثات",
                     destination: URL(string: "https://tanzil.net/docs/Text_License")!)
                    .font(.caption2)
                Text("فهرس صفحات مصحف المدينة (604 صفحة) من مشروع Mushaf-Learning/quran-text بترخيص CC BY-SA 4.0.")
                    .font(.caption2).foregroundStyle(.secondary)
                Link("مصدر فهرس الصفحات والترخيص",
                     destination: URL(string: "https://github.com/Mushaf-Learning/quran-text")!)
                    .font(.caption2)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private var finderSheet: some View {
        NavigationStack {
            Form {
                Section("اختر موضع القراءة") {
                    HStack(alignment: .center, spacing: 12) {
                        Picker("الصفحة", selection: $selectedPage) {
                            ForEach(1..<605, id: \.self) { page in
                                Text("صفحة \\(page)").tag(page)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(maxWidth: .infinity)

                        Picker("السورة", selection: $selectedSurahNumber) {
                            ForEach(surahs) { surah in
                                Text(surah.name).tag(surah.number)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(maxWidth: .infinity)
                    }
                    .frame(height: 150)
                }

                pageInformationSection
                openReadingSection
            }
            .navigationTitle("بحث عن سورة أو صفحة")
            .navigationBarTitleDisplayMode(.inline)
            .tint(MushafiTheme.gold)
            .preferredColorScheme(.dark)
            .toolbarBackground(MushafiTheme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("إغلاق") { showFinder = false }
                }
            }
            .onChange(of: selectedPage) { page in
                if let start = pageStarts.first(where: { $0.page == page }) {
                    selectedSurahNumber = start.sura
                }
            }
            .onChange(of: selectedSurahNumber) { number in
                if let firstPage = pageStarts.first(where: { $0.sura == number }) {
                    selectedPage = firstPage.page
                }
            }
        }
    }

    @ViewBuilder
    private var pageInformationSection: some View {
        if let start = pageStarts.first(where: { $0.page == selectedPage }),
           let surah = surahs.first(where: { $0.number == start.sura }) {
            Section {
                Text("الصفحة \\(selectedPage) تبدأ من سورة \\(surah.name) — الآية \\(start.aya)")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }

    private var openReadingSection: some View {
        Section {
            if let surah = surahs.first(where: { $0.number == selectedSurahNumber }) {
                NavigationLink {
                    SurahReaderView(
                        surah: surah,
                        startAt: selectedStartAyah,
                        pageStarts: pageStarts
                    )
                } label: {
                    Text("فتح موضع القراءة")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
        }
    }

    private var selectedStartAyah: Int {
        pageStarts.first(where: { $0.page == selectedPage && $0.sura == selectedSurahNumber })?.aya
            ?? pageStarts.first(where: { $0.sura == selectedSurahNumber })?.aya
            ?? 1
    }
}

private struct SurahReaderView: View {
    let surah: SurahInfo
    let startAt: Int
    let pageStarts: [MushafPageStart]
    @AppStorage("mushafi.quran.lastSurah") private var lastSurah = 1
    @AppStorage("mushafi.quran.lastAyah") private var lastAyah = 1
    @AppStorage("mushafi.quran.lastPage") private var lastPage = 1
    @State private var verses: [String] = []
    @State private var loadError: String?
    @State private var refreshToken = UUID()

    private let verseCounts = [7,286,200,176,120,165,206,75,129,109,123,111,43,52,99,128,111,110,98,135,112,78,118,64,77,227,93,88,69,60,34,30,73,54,45,83,182,88,75,85,54,53,89,59,37,35,38,29,18,45,60,49,62,55,78,96,29,22,24,13,14,11,11,18,12,12,30,52,52,44,28,28,20,56,40,31,50,40,46,42,29,19,36,25,22,17,19,26,30,20,15,21,11,8,8,19,5,8,8,11,11,8,3,9,5,4,7,3,6,3,5,4,5,6]

    private var memorizedCount: Int {
        (1...surah.verses).filter {
            UserDefaults.standard.bool(forKey: memorizedKey($0))
        }.count
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    HStack {
                        Text("مُصْحَفِي")
                            .font(.system(size: 13, weight: .semibold, design: .serif))
                        Spacer()
                        Text("سورة \(surah.name)")
                            .font(.system(size: 13, weight: .medium, design: .serif))
                        Spacer()
                        Text("\(surah.number) / ١١٤")
                            .font(.system(size: 12, design: .serif))
                    }
                    .foregroundStyle(Color(red: 0.35, green: 0.29, blue: 0.19))
                    .padding(.horizontal, 22)
                    .padding(.vertical, 12)

                    VStack(spacing: 18) {
                        VStack(spacing: 8) {
                            Text("سُورَةُ \(surah.name)")
                                .font(.system(size: 28, weight: .semibold, design: .serif))
                                .foregroundStyle(Color(red: 0.22, green: 0.19, blue: 0.14))
                            HStack(spacing: 8) {
                                Rectangle().frame(height: 1)
                                Text("۞").font(.system(size: 18))
                                Rectangle().frame(height: 1)
                            }
                            .foregroundStyle(Color(red: 0.62, green: 0.49, blue: 0.27))
                            .frame(maxWidth: 190)
                        }
                        .padding(.top, 18)

                        if surah.number != 1 && surah.number != 9 {
                            Text("بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ")
                                .font(.system(size: 25, weight: .medium, design: .serif))
                                .foregroundStyle(Color(red: 0.25, green: 0.22, blue: 0.17))
                                .padding(.vertical, 8)
                        }

                        if let loadError {
                            VStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle")
                                Text(loadError)
                                    .multilineTextAlignment(.center)
                            }
                            .foregroundStyle(.red)
                            .padding(20)
                        } else if verses.isEmpty {
                            ProgressView("جارٍ تحميل السورة…")
                                .tint(Color(red: 0.48, green: 0.37, blue: 0.20))
                                .padding(28)
                        } else {
                            LazyVStack(spacing: 17) {
                                ForEach(Array(verses.enumerated()), id: \.offset) { index, text in
                                    verseLine(number: index + 1, text: text)
                                        .id(index + 1)
                                }
                            }
                            .padding(.horizontal, 8)
                        }

                        HStack(spacing: 8) {
                            Rectangle().frame(height: 1)
                            Text("۞").font(.system(size: 16))
                            Rectangle().frame(height: 1)
                        }
                        .foregroundStyle(Color(red: 0.62, green: 0.49, blue: 0.27))
                        .padding(.top, 12)

                        Text("الآيات المحفوظة: \(memorizedCount) من \(surah.verses)")
                            .font(.caption)
                            .foregroundStyle(Color(red: 0.43, green: 0.37, blue: 0.27))
                            .padding(.bottom, 18)
                    }
                    .padding(.horizontal, 19)
                    .frame(maxWidth: .infinity)
                    .background(Color(red: 0.985, green: 0.975, blue: 0.935))
                    .overlay {
                        RoundedRectangle(cornerRadius: 3)
                            .stroke(MushafiTheme.gold, lineWidth: 1.2)
                            .padding(6)
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 2)
                            .stroke(MushafiTheme.gold.opacity(0.45), lineWidth: 0.7)
                            .padding(10)
                    }
                    .padding(.horizontal, 10)
                    .padding(.bottom, 24)
                }
            }
            .background(MushafiTheme.background.ignoresSafeArea())
            .onAppear {
                loadVerses()
                saveProgress(for: startAt)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    proxy.scrollTo(startAt, anchor: .top)
                }
            }
        }
        .navigationTitle(surah.name)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Text("الجزء")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    private func verseLine(number: Int, text: String) -> some View {
        let saved = UserDefaults.standard.bool(forKey: memorizedKey(number))
        return HStack(alignment: .firstTextBaseline, spacing: 5) {
            Text(text)
                .font(.system(size: 25, weight: .regular, design: .serif))
                .lineSpacing(13)
                .multilineTextAlignment(.center)
                .foregroundStyle(saved ? Color(red: 0.24, green: 0.39, blue: 0.29) : Color(red: 0.19, green: 0.17, blue: 0.13))
            Text("﴿\(number)﴾")
                .font(.system(size: 18, weight: .medium, design: .serif))
                .foregroundStyle(Color(red: 0.57, green: 0.43, blue: 0.22))
                .fixedSize()
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .onAppear {
            saveProgress(for: number)
        }
        .onTapGesture(count: 2) {
            UserDefaults.standard.set(!saved, forKey: memorizedKey(number))
            saveProgress(for: number)
            refreshToken = UUID()
        }
        .id(refreshToken)
        .accessibilityHint(saved ? "اضغط مرتين لإلغاء الحفظ" : "اضغط مرتين لحفظ الآية")
    }

    private func saveProgress(for ayah: Int) {
        lastSurah = surah.number
        lastAyah = ayah
        lastPage = pageStarts.last(where: {
            $0.sura < surah.number || ($0.sura == surah.number && $0.aya <= ayah)
        })?.page ?? 1
    }

    private func memorizedKey(_ number: Int) -> String {
        "mushafi.quran.memorized.\(surah.number).\(number)"
    }

    private func loadVerses() {
        let fileName = String(format: "%03d", surah.number)
        let bundles = [Bundle.main] + Bundle.allBundles + Bundle.allFrameworks
        var candidates: [URL] = []

        for bundle in bundles {
            if let url = bundle.url(forResource: fileName, withExtension: "txt", subdirectory: "Quran") {
                candidates.append(url)
            }
            if let url = bundle.url(forResource: fileName, withExtension: "txt") {
                candidates.append(url)
            }
            if let root = bundle.resourceURL {
                candidates.append(root.appendingPathComponent("Quran", isDirectory: true)
                    .appendingPathComponent("\(fileName).txt"))
                candidates.append(root.appendingPathComponent("\(fileName).txt"))
                if let enumerator = FileManager.default.enumerator(
                    at: root,
                    includingPropertiesForKeys: nil,
                    options: [.skipsHiddenFiles]
                ) {
                    for case let url as URL in enumerator where url.lastPathComponent == "\(fileName).txt" {
                        candidates.append(url)
                        break
                    }
                }
            }
        }

        guard let url = candidates.first(where: { FileManager.default.fileExists(atPath: $0.path) }),
              let text = try? String(contentsOf: url, encoding: .utf8) else {
            loadError = "ملف سورة \(surah.name) غير موجود داخل التطبيق. أعد تثبيت أحدث نسخة بعد اكتمال البناء."
            return
        }

        let surahVerses = text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard surahVerses.count == surah.verses else {
            loadError = "ملف سورة \(surah.name) موجود، لكن عدد آياته لا يطابق العدد المعتمد."
            return
        }

        verses = surahVerses
        loadError = nil
    }
}
