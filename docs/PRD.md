# مصحفي — Product Requirements Document

## Product vision
مصحفي تطبيق إسلامي عربي RTL يجمع مواقيت الصلاة والقرآن والأذكار والتنبيهات في تجربة هادئة. الواجهات العامة سوداء وذهبية، بينما قارئ القرآن منفصل بصرياً بطابع مصحف المدينة: ورق فاتح، حبر أسود، وفواصل رمادية.

## Platforms and release strategy
- Android first, implemented natively with Kotlin and Jetpack Compose.
- Preserve the existing iOS SwiftUI project; do not replace it with a second cross-platform project.
- Offline-first for Quran text, bookmarks, dhikr progress, and prayer calculations from a saved location.

## Navigation map
1. الرئيسية: next-prayer countdown, five daily prayer times, city label, Quran and dhikr shortcuts, daily reminder.
2. القرآن: 114-surah index, surah search, verse reading, local bookmarks, last-read position. The current Android implementation renders verified bundled surah text; it is not yet the original 604-page Madinah page set.
3. الأذكار: morning, evening, after-prayer, sleep and other categories; repetition counter and locally persisted daily progress.
4. الصلاة والإشعارات: city selection, location permission, prayer notification switches, sound selection and test notification.

## Design tokens
| Token | Value |
|---|---|
| App background | #0B0B0D |
| Card surface | #151518 |
| Gold | #D4AF37 |
| Light gold | #E8CC79 |
| Primary text | #F5F2EA |
| Secondary text | #A5A5A5 |
| Mushaf paper | #F7F5F0 |
| Mushaf ink | #141416 |
| Mushaf ornaments | #6E737B |

- Arabic UI typography: Noto Sans Arabic / IBM Plex Sans Arabic.
- Quran typography and page assets must come from an authenticated, licensed Uthmani/Madinah source; do not substitute a generic Arabic UI font for a canonical mushaf.
- 4dp spacing base; common spacing 8/12/16/24/32dp; card radius 16–24dp.
- Keep all app navigation and settings RTL. Keep Quran reading page paper-like in classic mode and offer a separate dark reading mode in a later reader milestone.

## Functional requirements
### Prayer times
- Calculate locally from saved coordinates and selected calculation method.
- Support automatic location and manual city selection.
- Display all five prayers and update the next-prayer countdown once per second.
- Recalculate and reschedule after date, location, or calculation-method changes.

### Quran
- Bundle the complete verified Uthmani text for offline reading.
- Search surahs and verses; bookmark locally and restore last-read position.
- Next milestone: integrate the official Madinah 604-page assets after verifying provenance, license, page mapping and visual accuracy. Do not describe text reflow as page-faithful Madinah pages.

### Adhkar
- Categorized adhkar with per-item target counts.
- Persist counts locally and reset daily progress according to an explicit local-day policy.
- Add morning/evening reminders in a subsequent scheduler milestone.

### Adhan and notifications
- Separate ordinary notification from full adhan audio.
- The Android baseline currently supports selecting a user-provided audio URI and scheduling prayer notifications; per-prayer audio profiles and a curated licensed muadhdhin catalogue remain future work.
- Request notification and exact-alarm permissions only when needed; explain battery-optimization limits.

## Architecture
- Presentation: Compose screens, navigation, ViewModels/state holders.
- Domain: prayer calculation, Quran indexing/search, dhikr progression, reminder policies.
- Data: Room for bookmarks/progress/settings; DataStore for preferences; bundled Quran assets in app assets.
- Platform services: Android location APIs, AlarmManager for prayer alarms, WorkManager for flexible periodic reminders, Media3/foreground playback service for long-form adhan where permitted.

## Acceptance criteria
- RTL layouts render correctly at common Android screen sizes.
- Prayer calculations use the saved coordinates and chosen method.
- Countdown advances without user interaction and rolls to next-day Fajr correctly.
- Quran text and bookmarks remain available offline.
- Quran assets are not represented as official Madinah page scans until provenance and exact page mapping are verified.
- Notifications are permission-aware and re-scheduled after reboot/time-zone/date changes.
- Build workflow produces a debug APK before release is claimed.

## Known gaps to close before release
- Integrate licensed, page-faithful Madinah page images and 604-page navigation.
- Add a Quran night mode and robust last-read/bookmark UX.
- Implement per-prayer alert modes and licensed adhan audio library.
- Add morning/evening adhkar and daily advice scheduling.
- Verify the full app on a physical Android device, including reboot, permission denial, Doze and battery restrictions.
