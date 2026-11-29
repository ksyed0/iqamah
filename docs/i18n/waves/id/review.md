# Independent review: Indonesian (id)

Reviewer: independent model pass (not the translator). No native speaker was involved.

## Verdict

**OK, with minor fixes.** The translation is careful and idiomatic. Religious terminology follows the Kemenag/KBBI convention consistently (Subuh, Zuhur, Asar, Magrib, Isya; salat; azan; kiblat; sahur, berbuka; Idulfitri, Iduladha; Muharam, Syakban, Syawal, Zulhijah; Tasyrik; Asyura; Ayyamul Bidh; rukyat hilal). The fiqh rulings are framed correctly: *diharamkan* for Eid/Tashriq and *dimakruhkan* for fasting on Friday or Saturday alone. The Shia items are worded neutrally, and Isra Mikraj was correctly *not* used for 27 Rajab. Placeholders are intact. Since `id` is `plain_ok`, plurals use `other` only. Register ("Anda", imperative labels) is consistent. Literal digits stay ASCII.

| | Count |
|---|---|
| Entries reviewed | 431 translatable (all six catalogs; mirror-only keys inherit) |
| MUST-FIX | 0 |
| SHOULD-IMPROVE (applied in fixes.json) | 14 |
| COULD-NOT-JUDGE | 9 |
| Glossary changes | 2 (`eid`, `live-activity`) |

## MUST-FIX

None. I found no mistranslation, no doctrinally wrong wording, no broken grammar or plural, and no placeholder damage.

## SHOULD-IMPROVE (all applied in fixes.json)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Calc'd` | iqamah | Calc'd | Hitung | Reads as the imperative "Calculate!", not as a column of calculated values. | Hitungan |
| `Calc'd → adj → Final` | iqamah | Calc'd → adj → Final | Hitung → peny. → Akhir | Same as above, and keeps the legend consistent with the column. | Hitungan → peny. → Akhir |
| `Friday alone is discouraged…` | iqamah | Friday alone is discouraged… | Berpuasa hanya pada hari Jumat saja dimakruhkan… | "hanya … saja" is a pleonasm. | Berpuasa pada hari Jumat saja dimakruhkan. Pertimbangkan untuk menambah hari Kamis atau Sabtu. |
| `Saturday alone is discouraged…` | iqamah | Saturday alone is discouraged… | Berpuasa hanya pada hari Sabtu saja dimakruhkan… | Same pleonasm. | Berpuasa pada hari Sabtu saja dimakruhkan. Pertimbangkan untuk menambah hari Jumat. |
| `Keep current` | iqamah | Keep current | Tetap gunakan | Incomplete ("keep using …" what?). It reads as cut off on a button. | Pertahankan |
| `Live Activity (Dynamic Island)` | iqamah | Live Activity (Dynamic Island) | Live Activity (Dynamic Island) | Apple's Indonesian UI calls Live Activities "Aktivitas Langsung"; "Dynamic Island" stays English. | Aktivitas Langsung (Dynamic Island) |
| `Mute this prayer` | iqamah | Mute this prayer | Bisukan salat ini | "Silence this salat" sounds odd; what is muted is the azan. VoiceOver only, so length is not a concern. | Bisukan azan salat ini |
| `Unmute this prayer` | iqamah | Unmute this prayer | Aktifkan suara salat ini | Same as above. | Aktifkan suara azan salat ini |
| `Time until %@: %@` | iqamah | Time until %1$@: %2$@ | Waktu hingga %1$@: %2$@ | Literal; Indonesian countdowns say "sisa waktu menuju". | Sisa waktu menuju %1$@: %2$@ |
| `Time until next prayer` | iqamah | Time until next prayer | Waktu hingga salat berikutnya | Same as above. | Sisa waktu menuju salat berikutnya |
| `hilal.share.text` | iqamah | … · %2$@ of globe easily visible · … | … · %2$@ dari bumi mudah terlihat · … | "12% dari bumi mudah terlihat" says that 12% of the earth is itself easily visible. | Pantau Hilal · %1$@ · mudah terlihat di %2$@ wilayah bumi · via Iqamah |
| `settings.launchAtLogin.error` | iqamah | Couldn't enable start at login: %@ … | Tidak dapat mengaktifkan buka saat masuk: %@ … | Lowercase "buka saat masuk" reads as a broken clause. It names the toggle, so capitalise it as the toggle is. | Tidak dapat mengaktifkan Buka saat Masuk: %@. Coba buka Pengaturan Sistem → Umum → Item Masuk untuk mengaktifkan Iqamah. |
| `notification.prayerTime.body` | Core | It is time for %@ | Sudah waktunya %@ | Colloquial. The established Indonesian formula for prayer-time announcements is "Telah masuk waktu …". | Telah masuk waktu %@ |
| `Heading unavailable` | Watch | Heading unavailable | Arah hadap tidak tersedia | "Arah hadap" is a literal rendering of "heading". For a compass reading, "arah kompas" is the natural term. | Arah kompas tidak tersedia |

## COULD-NOT-JUDGE (for a future native reviewer)

| key | current | doubt |
|---|---|---|
| `Live Activity` (above) | Aktivitas Langsung | I am fairly confident this is Apple's id term, but I did not verify it on a device. Revert it (and the glossary entry) if Apple's resources differ. |
| `banner.arc.maghribShort` | Magrib | 6 characters against a ~5 hint. The translator kept the full name deliberately; check the fit on the banner arc. |
| `NEXT`, `popover.moon.firstQuarter` / `lastQuarter` | BERIKUTNYA, Kuartal 1, Kuartal 3 | These are long for "very short" uppercase badges. They may truncate; possible short forms are "KUARTIR I" or "Q1". |
| `moon.phase.firstQuarter` / `lastQuarter` | Kuartal pertama / Kuartal terakhir | Both "Kuartal" and "Kuartir" (and the older "Perbani") occur in Indonesian astronomy writing. Check which one BMKG/LAPAN currently use. |
| `Annual: 27 Rajab — Mab'ath an-Nabi` | Mab'ats an-Nabi | There is no settled Indonesian term. Ask an Indonesian Shia (e.g. IJABI) reader. |
| `Civil` / `Tabular` | Sipil / Tabular | Indonesian falak usage calls both variants "hisab urfi". The current labels keep the distinction and are acceptable. |
| `complication.countdown.*`, `%@: %@%lldm` | `2j 14mnt`, `+2 mnt` | The abbreviations are correct but inconsistent in spacing. Check whether `2j 14m` fits the watch face better. |
| `watch.locationSetup.enableInSettings` | Pengaturan Watch | It depends on whether the iPhone "Watch" app or the watch's own Settings app is meant. |
| `adhaan.name.tone_hero` | Pahlawan | The tone name could stay "Hero" if it should match the macOS system sound name. |

## Glossary

I agree with all prayer, month, fiqh-school and calculation-method choices. They are consistent and correctly spelled per KBBI and Kemenag. "Subuh" and "Terbit" are right for prayer tables, "Berbuka" is right for the Iftar label, and "Nisfu Syakban" is the usual Indonesian name. I disagree with two terms (see `glossary-fixes.json`):

- **`eid`**: the term "Id" is a substring of nearly every Indonesian sentence ("tidak", "aplikasi"), so the gate can never fail. Use "Idul" (alt "Hari Raya"), which still matches Idulfitri and Iduladha, the only Eid occurrences.
- **`live-activity`**: change to "Aktivitas Langsung" (alt "Live Activity"), as in the table above.

The `maghrib` alt "Mgrb" is unused and harmless.

## Agreement with the translator's flagged doubts (NOTES.md, read last)

- I agree with: haram/makruh wording; Makkah; Standar; Azimut; Ke-29/Ke-30; Malam Nisfu Syakban; Layar/Tampilan; keeping the HMNAO and Indian Astronomical Ephemeris names in English; Buka saat Masuk and Item Masuk (the translator verified both on disk).
- "Aktifkan suara" for Unmute is acceptable; I left it unchanged.
- The `hilal.share.text` doubt was valid; I fixed it.
