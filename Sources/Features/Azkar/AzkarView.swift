import SwiftUI

private struct Dhikr: Identifiable {
    let id: String
    let text: String
    let repetitions: Int
    let note: String
}

struct AzkarView: View {
    @AppStorage("mushafi.azkar.group") private var storedGroup = "الصباح"
    @AppStorage("mushafi.azkar.lastReset") private var lastReset = ""
    @State private var selectedGroup = "الصباح"
    @State private var currentIndex = 0
    @State private var counts: [String: Int] = [:]
    private let groups = ["الصباح", "المساء", "بعد الصلاة", "النوم", "الاستيقاظ", "دخول الخلاء", "الخروج من الخلاء", "دخول المنزل", "الخروج من المنزل", "المسجد", "الطعام", "السفر", "الكرب", "المطر"]
    private let items: [String: [Dhikr]] = [
        "الصباح": [
            .init(id:"m1",text:"أصبحنا وأصبح الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير. رب أسألك خير ما في هذا اليوم وخير ما بعده، وأعوذ بك من شر ما في هذا اليوم وشر ما بعده.",repetitions:1,note:"مرة واحدة"),
            .init(id:"m2",text:"اللهم بك أصبحنا، وبك أمسينا، وبك نحيا، وبك نموت، وإليك النشور.",repetitions:1,note:"مرة واحدة"),
            .init(id:"m3",text:"اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء بذنبي، فاغفر لي؛ فإنه لا يغفر الذنوب إلا أنت.",repetitions:1,note:"سيد الاستغفار"),
            .init(id:"m4",text:"رضيت بالله ربًا، وبالإسلام دينًا، وبمحمد ﷺ نبيًا.",repetitions:3,note:"ثلاث مرات"),
            .init(id:"m5",text:"بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم.",repetitions:3,note:"ثلاث مرات"),
            .init(id:"m6",text:"اللهم إني أسألك العفو والعافية في الدنيا والآخرة، اللهم إني أسألك العفو والعافية في ديني ودنياي وأهلي ومالي.",repetitions:1,note:"مرة واحدة"),
            .init(id:"m7",text:"اللهم عافني في بدني، اللهم عافني في سمعي، اللهم عافني في بصري، لا إله إلا أنت.",repetitions:3,note:"ثلاث مرات"),
            .init(id:"m8",text:"يا حي يا قيوم برحمتك أستغيث، أصلح لي شأني كله، ولا تكلني إلى نفسي طرفة عين.",repetitions:1,note:"مرة واحدة"),
            .init(id:"m9",text:"سبحان الله وبحمده.",repetitions:100,note:"مئة مرة"),
            .init(id:"m10",text:"لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.",repetitions:100,note:"مئة مرة")
        ],
        "المساء": [
            .init(id:"e1",text:"أمسينا وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير. رب أسألك خير ما في هذه الليلة وخير ما بعدها، وأعوذ بك من شر ما في هذه الليلة وشر ما بعدها.",repetitions:1,note:"مرة واحدة"),
            .init(id:"e2",text:"اللهم بك أمسينا، وبك أصبحنا، وبك نحيا، وبك نموت، وإليك المصير.",repetitions:1,note:"مرة واحدة"),
            .init(id:"e3",text:"اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء بذنبي، فاغفر لي؛ فإنه لا يغفر الذنوب إلا أنت.",repetitions:1,note:"سيد الاستغفار"),
            .init(id:"e4",text:"رضيت بالله ربًا، وبالإسلام دينًا، وبمحمد ﷺ نبيًا.",repetitions:3,note:"ثلاث مرات"),
            .init(id:"e5",text:"بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم.",repetitions:3,note:"ثلاث مرات"),
            .init(id:"e6",text:"أعوذ بكلمات الله التامات من شر ما خلق.",repetitions:3,note:"ثلاث مرات"),
            .init(id:"e7",text:"اللهم إني أسألك العفو والعافية في الدنيا والآخرة.",repetitions:1,note:"مرة واحدة"),
            .init(id:"e8",text:"يا حي يا قيوم برحمتك أستغيث، أصلح لي شأني كله، ولا تكلني إلى نفسي طرفة عين.",repetitions:1,note:"مرة واحدة"),
            .init(id:"e9",text:"سبحان الله وبحمده.",repetitions:100,note:"مئة مرة")
        ],
        "بعد الصلاة": [
            .init(id:"a1",text:"أستغفر الله.",repetitions:3,note:"ثلاث مرات"),
            .init(id:"a2",text:"اللهم أنت السلام ومنك السلام، تباركت يا ذا الجلال والإكرام.",repetitions:1,note:"مرة واحدة"),
            .init(id:"a3",text:"سبحان الله.",repetitions:33,note:"ثلاث وثلاثون مرة"),
            .init(id:"a4",text:"الحمد لله.",repetitions:33,note:"ثلاث وثلاثون مرة"),
            .init(id:"a5",text:"الله أكبر.",repetitions:33,note:"ثلاث وثلاثون مرة"),
            .init(id:"a6",text:"لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.",repetitions:1,note:"تمام المئة"),
            .init(id:"a7",text:"آية الكرسي: الله لا إله إلا هو الحي القيوم لا تأخذه سنة ولا نوم له ما في السماوات وما في الأرض...",repetitions:1,note:"مرة واحدة")
        ],
        "النوم": [
            .init(id:"s1",text:"باسمك اللهم أموت وأحيا.",repetitions:1,note:"مرة واحدة"),
            .init(id:"s2",text:"اللهم قني عذابك يوم تبعث عبادك.",repetitions:3,note:"ثلاث مرات"),
            .init(id:"s3",text:"سبحان الله.",repetitions:33,note:"ثلاث وثلاثون مرة"),
            .init(id:"s4",text:"الحمد لله.",repetitions:33,note:"ثلاث وثلاثون مرة"),
            .init(id:"s5",text:"الله أكبر.",repetitions:34,note:"أربع وثلاثون مرة")
        ],
        "الاستيقاظ": [
            .init(id:"w1",text:"الحمد لله الذي أحيانا بعدما أماتنا وإليه النشور.",repetitions:1,note:"مرة واحدة"),
            .init(id:"w2",text:"لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير، سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر، ولا حول ولا قوة إلا بالله.",repetitions:1,note:"مرة واحدة")
        ],
        "دخول الخلاء": [.init(id:"b1",text:"بسم الله، اللهم إني أعوذ بك من الخبث والخبائث.",repetitions:1,note:"قبل الدخول")],
        "الخروج من الخلاء": [.init(id:"b2",text:"غفرانك.",repetitions:1,note:"مرة واحدة")],
        "دخول المنزل": [.init(id:"h1",text:"بسم الله ولجنا، وبسم الله خرجنا، وعلى ربنا توكلنا.",repetitions:1,note:"عند الدخول")],
        "الخروج من المنزل": [.init(id:"h2",text:"بسم الله، توكلت على الله، ولا حول ولا قوة إلا بالله.",repetitions:1,note:"عند الخروج")],
        "المسجد": [
            .init(id:"msh1",text:"اللهم افتح لي أبواب رحمتك.",repetitions:1,note:"عند الدخول"),
            .init(id:"msh2",text:"بسم الله، والصلاة والسلام على رسول الله، اللهم إني أسألك من فضلك.",repetitions:1,note:"عند الخروج")
        ],
        "الطعام": [
            .init(id:"f1",text:"بسم الله.",repetitions:1,note:"قبل الطعام"),
            .init(id:"f2",text:"الحمد لله الذي أطعمني هذا ورزقنيه من غير حول مني ولا قوة.",repetitions:1,note:"بعد الطعام")
        ],
        "السفر": [
            .init(id:"t1",text:"الله أكبر، الله أكبر، الله أكبر، سبحان الذي سخر لنا هذا وما كنا له مقرنين وإنا إلى ربنا لمنقلبون.",repetitions:1,note:"دعاء الركوب والسفر"),
            .init(id:"t2",text:"اللهم إنا نسألك في سفرنا هذا البر والتقوى، ومن العمل ما ترضى.",repetitions:1,note:"من دعاء السفر")
        ],
        "الكرب": [
            .init(id:"d1",text:"لا إله إلا الله العظيم الحليم، لا إله إلا الله رب العرش العظيم، لا إله إلا الله رب السماوات ورب الأرض ورب العرش الكريم.",repetitions:1,note:"دعاء الكرب"),
            .init(id:"d2",text:"اللهم رحمتك أرجو، فلا تكلني إلى نفسي طرفة عين، وأصلح لي شأني كله، لا إله إلا أنت.",repetitions:1,note:"دعاء الكرب")
        ],
        "المطر": [
            .init(id:"r1",text:"اللهم صيبًا نافعًا.",repetitions:1,note:"عند نزول المطر"),
            .init(id:"r2",text:"مُطرنا بفضل الله ورحمته.",repetitions:1,note:"بعد نزول المطر")
        ]
    ]
    private var list: [Dhikr] { items[selectedGroup] ?? [] }
    private var doneCount: Int { list.filter { (counts[$0.id] ?? 0) >= $0.repetitions }.count }
    private var progress: Double { list.isEmpty ? 0 : Double(doneCount) / Double(list.count) }
    private var item: Dhikr? { list.indices.contains(currentIndex) ? list[currentIndex] : nil }

    var body: some View {
        VStack(spacing:18) {
            ScrollView(.horizontal,showsIndicators:false) {
                HStack { ForEach(groups,id:\.self) { group in
                    Button(group) { selectedGroup=group }
                        .font(.subheadline.bold()).foregroundStyle(selectedGroup == group ? MushafiTheme.background : MushafiTheme.gold)
                        .padding(.horizontal,15).padding(.vertical,10)
                        .background(selectedGroup == group ? MushafiTheme.gold : MushafiTheme.surface,in:Capsule())
                }}.padding(.horizontal,18)
            }
            VStack(alignment:.trailing,spacing:9) {
                HStack { Text("\(Int(progress*100))٪").foregroundStyle(MushafiTheme.gold).font(.title3.bold()); Spacer(); Text("إنجاز مجموعة \(selectedGroup)").foregroundStyle(.white).font(.headline) }
                GeometryReader { p in ZStack(alignment:.trailing) { Capsule().fill(MushafiTheme.surfaceRaised); Capsule().fill(MushafiTheme.gold).frame(width:p.size.width*progress) } }.frame(height:8)
                Text("\(doneCount) من \(list.count) أذكار مكتملة").font(.caption).foregroundStyle(MushafiTheme.muted)
            }.padding(.horizontal,20)

            if let item {
                HStack { Text("ذكر \(currentIndex+1) من \(list.count)"); Spacer(); Text(item.note).foregroundStyle(MushafiTheme.gold) }
                    .font(.caption).foregroundStyle(MushafiTheme.muted).padding(.horizontal,20)
                Spacer(minLength:4)
                Text(item.text)
                    .font(.system(size:25,weight:.medium,design:.serif)).foregroundStyle(MushafiTheme.goldLight)
                    .lineSpacing(12).multilineTextAlignment(.center).frame(maxWidth:.infinity,maxHeight:.infinity)
                    .padding(26).background(MushafiTheme.surfaceRaised,in:RoundedRectangle(cornerRadius:28))
                    .overlay(RoundedRectangle(cornerRadius:28).stroke(MushafiTheme.gold.opacity(0.25),lineWidth:1))
                    .padding(.horizontal,18)
                let count=counts[item.id] ?? 0
                Button {
                    guard count < item.repetitions else { return }
                    let next=count+1; counts[item.id]=next
                    UserDefaults.standard.set(next,forKey:key(item.id))
                    if next >= item.repetitions {
                        DispatchQueue.main.asyncAfter(deadline:.now()+0.4) {
                            withAnimation { currentIndex = min(currentIndex+1,list.count) }
                        }
                    }
                } label: {
                    VStack(spacing:5) {
                        Text(count >= item.repetitions ? "اكتمل الذكر ✓" : "اضغط للتسبيح").font(.headline)
                        Text("\(count) / \(item.repetitions)").font(.system(size:25,weight:.bold,design:.rounded).monospacedDigit())
                    }.foregroundStyle(MushafiTheme.background).frame(maxWidth:.infinity).padding(.vertical,17).background(MushafiTheme.gold,in:RoundedRectangle(cornerRadius:20))
                }.disabled(count >= item.repetitions).padding(.horizontal,18)
                Spacer(minLength:0)
            } else {
                Spacer()
                Image(systemName:"checkmark.seal.fill").font(.system(size:58)).foregroundStyle(MushafiTheme.gold)
                Text("أتممت أذكار \(selectedGroup)").font(.title2.bold()).foregroundStyle(MushafiTheme.goldLight)
                Text("بارك الله في ذكرك وتقبّل منك").foregroundStyle(MushafiTheme.muted)
                Text("١٠٠٪").font(.largeTitle.bold()).foregroundStyle(MushafiTheme.gold)
                Button("إعادة المجموعة") {
                    for d in list { counts[d.id]=0; UserDefaults.standard.removeObject(forKey:key(d.id)) }
                    currentIndex=0
                }.buttonStyle(.borderedProminent).tint(MushafiTheme.gold)
                Spacer()
            }
            if currentIndex > 0 {
                Button { withAnimation { currentIndex=max(0,currentIndex-1) } } label: {
                    Label("الذكر السابق",systemImage:"chevron.right").foregroundStyle(MushafiTheme.gold)
                        .frame(maxWidth:.infinity).padding(13).background(MushafiTheme.surface,in:RoundedRectangle(cornerRadius:15))
                }.padding(.horizontal,18)
            }
        }
        .padding(.top,10).padding(.bottom,14).background(MushafiTheme.background.ignoresSafeArea())
        .navigationTitle("الأذكار").navigationBarTitleDisplayMode(.inline)
        .environment(\.layoutDirection,.rightToLeft)
        .onAppear { selectedGroup=storedGroup; resetIfNeeded() }
        .onChange(of:selectedGroup) { group in
            storedGroup=group
            currentIndex=list.firstIndex(where:{ (counts[$0.id] ?? 0) < $0.repetitions }) ?? list.count
        }
    }
    private func key(_ id:String)->String { "mushafi.azkar.count.\(id)" }
    private func resetIfNeeded() {
        let today=Calendar.current.startOfDay(for:Date()).formatted(.iso8601.year().month().day().dateSeparator(.dash))
        if lastReset != today {
            lastReset=today
            for group in items.values { for d in group { UserDefaults.standard.removeObject(forKey:key(d.id)) } }
        }
        var loaded:[String:Int]=[:]
        for group in items.values { for d in group { loaded[d.id]=UserDefaults.standard.integer(forKey:key(d.id)) } }
        counts=loaded
        currentIndex=list.firstIndex(where:{ (loaded[$0.id] ?? 0) < $0.repetitions }) ?? list.count
    }
}