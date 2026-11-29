# Turkish (tr, Turkey) translation notes

Region/script: Turkish as used in Turkey, Latin script. Prayer names follow the Diyanet vakit names (İmsak, Güneş, Öğle, İkindi, Akşam, Yatsı). Digits in source literals stay ASCII (24, 25 km, 29., 13:30). Plurals: Turkish needs one/other only and nouns do not inflect after a numeral, so both forms carry the same text. Register: buttons and labels use the short imperative (Apple Turkish style: Kaydet, İptal); sentences addressed to the user use the polite "siz" form (seçin, dokunun). Sentence case throughout; feature name "Hilal Gözlemi" capitalised. Placeholders (%@ prayer names) never take suffixes; wording uses separate words (vaktine, için).

Gates were run on a scratch copy only (apply + `check_catalogs.py --lang tr --require-glossary` exit 0); the shared catalogs are untouched.

| id / key | English | Choice | Alternatives / doubt |
|---|---|---|---|
| fajr / prayer.fajr | Fajr | İmsak | Diyanet vakit name; the prayer itself is "Sabah namazı". Spec convention says İmsak. |
| duha / prayer.duha | Duha | Kuşluk (subtitle "Duha namazı") | Turkish name is Kuşluk; Duha is understood by fewer people. |
| tahajjud | Tahajjud | Teheccüd | Alt: Gece namazı (used as subtitle). |
| mabath | Mab'ath an-Nabi | Mebas (peygamberliğin başlangıcı) | Mainly a Shia observance, no established Turkish name; in Turkey 27 Recep is Miraç Kandili. Needs native/owner check. |
| ayyam-al-beed | Ayyam al-Beed | Eyyâm-ı Bîz | spelling variants (Eyyâm-ı Biyz). |
| arafah | Day of Arafah | Arefe günü | |
| laylat-al-baraah | Laylat al-Bara'ah | Berat Kandili | |
| tasua | Tasu'a | Tasua | |
| calc-mwl | Muslim World League | Müslüman Dünya Birliği | Also seen: Dünya İslam Birliği, İslam Dünyası Birliği, Rabıta. |
| calc-egypt | Egyptian General Authority of Survey | Mısır Genel Etüt Kurumu | Literal rendering; no established Turkish name known. |
| calc-isna | Islamic Society of North America | Kuzey Amerika İslam Cemiyeti (ISNA) | |
| calc-umm-al-qura | Umm Al-Qura | Ümmü'l-Kura | Ümmül Kura / Ümmü'l-Kurâ variants. |
| live-activity | Live Activity | Canlı Etkinlik | Apple's Turkish term, recalled from memory, not verified in Settings. |
| Login Items path | System Settings → General → Login Items | Sistem Ayarları → Genel → Oturum Açma Öğeleri | Apple terms from memory, not verified; "Gizlilik ve Güvenlik > Konum Servisleri" likewise. |
| Fasting is forbidden today | forbidden | yasaktır | "haramdır" is the religious alternative. |
| Annual: Ashura / Tasu'a / Arafah etc. | | Turkish month names Muharrem, Recep, Şaban, Şevval, Zilhicce | |
| moveAlert.currentLocationFallback + alert strings | your current location | bulunduğunuz yer | Mid-sentence "civarında görünüyorsunuz"; tautological like the English fallback. |
| from %@ | from %@ | Başlangıç: %@ | A suffix on the city name is impossible with a placeholder. |
| qiblah.panel.bearing | Bearing | Açı | Alt: Kerteriz (technical). |
| popover.moon.firstQuarter / lastQuarter | 1st Qtr / 3rd Qtr | 1. dör. / Son dör. | Uppercased by the app; check fit. |
| NEXT / CLOSE / STOP / TIME FOR PRAYER | | SONRAKİ / KAPAT / DURDUR / NAMAZ VAKTİ | Literal uppercase with Turkish İ; if the app uppercases other strings with a non-Turkish locale, İ/ı may break (check). |
| e.g. 1:30 PM | | ör. 1:30 ÖS | ÖS = öğleden sonra; Turkey normally uses 24-hour. |
| Adj / Calc'd / Final | | Düz. / Hesap / Son | Very short column headers. |
| Hero tone | Hero | Kahraman | |
| Hilal Watch | | Hilal Gözlemi | Alt: Hilal Takibi. Also used for "Moon Sighting". |
| a11y.listSeparator | ', ' | ', ' | Identical to English by design (punctuation). |
| Tooltips | "tap" | dokunun | Kept from English even for macOS tooltips (English also says tap). |

No cognates were needed (cognates/tr.json unchanged, empty). No string was left untranslated.
