# Malay (ms, Malaysia): independent review

Reviewer: a different model from the translator. Inputs: `work.json`, `translations.json`, `glossary.json`, `docs/i18n/glossary.md` and `ar-pilot/TRANSLATION_NOTES.md`. I read `NOTES.md` only after forming my verdicts. I checked Apple terms against this Mac's `ms` loctables.

## Verdict: needs fixes (small ones)

Overall this is a good translation. It uses Malaysian Malay rather than Indonesian, with JAKIM prayer names (Subuh, Syuruk, Zohor, Asar, Maghrib, Isyak) and DBP spelling. The religious terms are right and respectful: Azan, Kiblat, Sahur, Berbuka, Hari Raya Aidilfitri/Aidiladha, Tasyrik, Asyura, Ayyamul Bidh, Nisfu Syaaban and Cerapan Hilal. The register ("anda", imperative buttons) is consistent. Placeholders are intact. Plurals are correct: Malay needs only `other`.

- Entries reviewed: 431
- MUST-FIX: 1
- SHOULD-IMPROVE: 19, all applied. `fixes.json` holds 20 nodes: these 19 plus the must-fix.
- COULD-NOT-JUDGE: 12
- Glossary: 1 change (`glossary-fixes.json`)

Apple terms checked in the system loctables (`ms`):
- **Confirmed:** "Seting Sistem", "Umum", "Item Log Masuk", "Privasi & Keselamatan", "Perkhidmatan Lokasi", "Aktiviti Langsung", "Kongsi", "Cuba Lagi" and "Tutup" (Dismiss). Two of these, "Seting Sistem" and "Perkhidmatan Lokasi", were unverified in NOTES.md. They are confirmed now.
- **Henti:** Apple uses "Henti" for Stop.
- **Buka apabila Log Masuk:** this is Apple's term for "Open at Login".
- **Lock Screen:** Apple is inconsistent. "Skrin Kunci" is the Lock Screen settings pane name, while "Kunci Skrin" appears in System Settings, Notifications and Control Center. I left this as could-not-judge.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Crescent visibility follows…` | iqamah | …making sighting difficult even when geometrically elongated. | …walaupun secara geometri ia sudah memanjang. | Mistranslation. "Elongated" here means the Moon–Sun elongation is large enough. "Memanjang" means physically stretched or lengthened, which makes the astronomy wrong. | …menyukarkan cerapan walaupun elongasinya mencukupi dari segi geometri. |

## SHOULD-IMPROVE (all applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Her Majesty's Nautical Almanac Office refinement…` | iqamah | Her Majesty's Nautical Almanac Office… | …oleh Pejabat Almanak Nautika Baginda (HMNAO) | In an Islamic app, "Baginda" alone most readily evokes the Prophet ﷺ. Malay renders HM institutions as "Diraja". I added "British" so readers do not assume a Malaysian royal office. | Penambahbaikan kriteria Yallop oleh Pejabat Almanak Nautika Diraja British (HMNAO). … |
| `STOP` | iqamah | STOP | BERHENTI | "Berhenti" is intransitive ("come to a halt"). Apple's Malay Stop button is "Henti". | HENTI |
| `Stop` | iqamah | Stop | Berhenti | Same as above. | Henti |
| `Launch at Login` | iqamah | Launch at Login | Lancarkan semasa Log Masuk | Apple's Malay wording for this macOS setting is "Buka apabila Log Masuk". | Buka apabila Log Masuk |
| `settings.launchAtLogin.approvalInfo` | iqamah | Iqamah is asking to launch at login… | Iqamah meminta untuk dilancarkan semasa log masuk… | Aligned with the toggle wording above, so one feature does not use two verbs. | Iqamah meminta untuk dibuka apabila log masuk. Sila luluskan dalam Seting Sistem → Umum → Item Log Masuk. |
| `settings.launchAtLogin.error` | iqamah | Couldn't enable start at login: %@… | Tidak dapat mendayakan permulaan semasa log masuk: %@… | Same alignment. | Tidak dapat mendayakan buka apabila log masuk: %@. Cuba buka Seting Sistem → Umum → Item Log Masuk untuk mendayakan Iqamah. |
| `On launch, check your current location and offer to switch cities if you've moved.` | iqamah | On launch, check… | Semasa dilancarkan, semak lokasi semasa anda dan tawarkan… | The clause has no subject, and the imperative "semak/tawarkan" tells the user to do the checking. This caption describes what the app does. "Semasa … semasa" also repeats. | Apabila dibuka, aplikasi menyemak lokasi semasa anda dan menawarkan pertukaran bandar jika anda telah berpindah. |
| `On launch, check … more than 25 kilometers…` | iqamah | …and prompt to switch cities… | …dan gesa untuk menukar bandar… | Same problem as above. "Gesa" (urge, press) is too strong and literal for "prompt". | Apabila dibuka, aplikasi menyemak lokasi semasa anda dan bertanya sama ada anda mahu menukar bandar jika anda telah berpindah lebih daripada 25 kilometer dari bandar yang disimpan. |
| `Fasting is forbidden today` | iqamah | Fasting is forbidden today | Berpuasa diharamkan hari ini | The ruling is correct. The natural Malay fiqh phrasing is "Haram berpuasa…", which is shorter and fits a banner. | Haram berpuasa hari ini |
| `Friday alone is discouraged…` | iqamah | Friday alone is discouraged. | Hari Jumaat sahaja tidak digalakkan. | Literally "Friday alone is discouraged", which reads as if the day itself were discouraged. Naming the fast makes it clear. "Tidak digalakkan" is kept: it is neutral, as the source is. | Berpuasa pada hari Jumaat sahaja tidak digalakkan. Pertimbangkan untuk menambah hari Khamis atau Sabtu. |
| `Saturday alone is discouraged…` | iqamah | Saturday alone is discouraged. | Hari Sabtu sahaja tidak digalakkan. | Same as above. | Berpuasa pada hari Sabtu sahaja tidak digalakkan. Pertimbangkan untuk menambah hari Jumaat. |
| `Implemented by` | iqamah | Implemented by | Dilaksanakan oleh | "Dilaksanakan" means carried out or executed (a policy, a plan). "Dibangunkan oleh" is the standard credit for a developer. | Dibangunkan oleh |
| `compass.SE` | iqamah (+ watch mirror) | SE | Tg | Inconsistent case: the other intercardinals are TL, BL and BD. The standard abbreviation of Tenggara is TG. | TG |
| `prayerRow.a11y.adjusted` | iqamah | adjusted %lld min | dilaras %lld min | The standard passive of "laras" (adjust) is "dilaraskan", matching "pelarasan" elsewhere. | dilaraskan %lld min |
| `settings.language.restartAlert.title` | iqamah | Restart to apply | Mulakan semula untuk menggunakan | The transitive "menggunakan" has no object, so the title reads as truncated. | Mulakan semula untuk menggunakan perubahan |
| `hilal.share.text` | iqamah | …· %2$@ of globe easily visible ·… | …· %2$@ glob mudah dilihat ·… | "12% glob mudah dilihat" is word-for-word and ungrammatical. | Cerapan Hilal · %1$@ · mudah dilihat di %2$@ glob · melalui Iqamah |
| `Configure triggers + reminders on iPhone or Mac` | IqamahWatch | Configure triggers + reminders… | Konfigurasikan pencetus + peringatan… | "Pencetus" (trigger, instigator) means nothing to a user. The triggers are the fasting days that switch Fasting Mode on; the Arabic pilot review made the same fix. | Tetapkan hari puasa + peringatan pada iPhone atau Mac |
| `Sunnah` | IqamahWatch | Sunnah (watch screen title) | Sunat | Standalone, "sunat" is commonly read as circumcision. The translator flagged this too. | Solat Sunat |
| `You appear to be in %@, ~%@ from %@. Switch?` | IqamahWatch | You appear to be in… | Anda kelihatan berada di… | "Kelihatan" means "look (visually)", a literal calque. "Nampaknya" is the idiom, and the iOS/macOS version of this alert already uses it. | Nampaknya anda berada di %1$@, ~%2$@ dari %3$@. Tukar? |

## COULD-NOT-JUDGE (for a future native reviewer)

| key | English | current | question |
|---|---|---|---|
| `Mute` / `Unmute` family | Mute / Unmute | Bisukan / Nyahbisukan | Common in Malaysian software. One Apple loctable uses "Senyap" for Mute, so a native speaker should confirm which Apple uses on iOS. |
| `menu.quit` | Quit Iqamah | Keluar daripada Iqamah | Apple's app menu may use "Keluar Iqamah"; I could not find the template. |
| `Adj` | Adj | Lar. | This is not an established abbreviation. It needs checking against the column width, and "Laras" may be clearer. |
| `Tabular` | Tabular (Hijri calendar) | Berjadual | Malaysian falak usage may prefer "Istilahi" or "Aritmetik". |
| `Annual: 27 Rajab — Mab'ath an-Nabi` | Mab'ath an-Nabi | kept transliterated | This is acceptable for a Shia-only toggle. A native Shia Malay speaker might prefer "Hari Bi'thah". |
| `Annual: Tasu'a (9 Muharram)` | Tasu'a | Tasu'a | Malay has no established form. |
| `moon.phase.*Gibbous`, `*Crescent` | Waxing/Waning … | Cembung/Sabit Membesar/Mengecil | These are descriptive. Malaysian falak texts may use "Bulan Cembung Awal/Akhir" or similar. |
| `watch.locationSetup.enableInSettings` | Enable location in Watch Settings | Dayakan lokasi dalam Seting Watch | This depends on whether the target is the watch's Settings app ("Seting") or the iPhone Watch app. |
| `complication.countdown.*`, `%@: %@%lldm` | 2h 14m | 2j 14min | "j/min" is acceptable, but width on small complications needs checking on a device. |
| `Shows prayer countdown in Dynamic Island and on the lock screen all day` | …on the lock screen… | …pada Kunci Skrin… | Should this be "Skrin Kunci" (unambiguously the noun, and the Lock Screen pane name) or "Kunci Skrin"? The macOS loctables use both forms. Check iOS Settings in Malay. |
| `until next` | until next (caption under the iPad countdown) | hingga seterusnya | Without a noun this is close to "dan seterusnya" ("and so on"). "hingga solat seterusnya" or a "… lagi" construction may read better if the width allows. |
| `Calibrated` | Calibrated | Telah ditentukur | This is correct. The shorter "Ditentukur" may suit visionOS better. |

## Glossary choices

I agree with every term. There is one change:

- `muharram`: remove the alt "Maal Hijrah". It names the Islamic New Year (1 Muharram), not the month, so it must not satisfy the Muharram term.

On the translator's flagged doubts:
- **Agree:** Cerapan Hilal / Cerapan Anak Bulan, Berbuka, Piawai (Syafie/Maliki/Hanbali), Liga Muslim Sedunia, Malam Nisfu Syaaban, Petang ke-29, Azimut and "tidak digalakkan" (it is neutral, as the source is; do not escalate it to "makruh").
- **Changed:** "Sunat" as a standalone watch title is now "Solat Sunat".
