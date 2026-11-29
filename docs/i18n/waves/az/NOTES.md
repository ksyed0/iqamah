# Azerbaijani (az) translation notes

Language/region/script calls: Azerbaijani as used in Azerbaijan, **Latin script** (ə ı ö ü ç ş ğ; the modern 1991 alphabet). No Cyrillic, no Iranian-Azerbaijani Arabic script. Azerbaijani-Muslim usage (Shia-majority context, Caferi): the translator is not a native speaker and az is a low-resource language, so every item below needs native review. Status: all strings `needs_review`; nothing here is native-verified.

Register: polite plural ("siz") for messages, VoiceOver labels, hints, tooltips and instructions (toxunun, seçin, açın). Controls (buttons and toggle titles) use the short bare imperative as is common in Azerbaijani UIs (Saxla, Ləğv et, Davam et, Bağla, Aktiv et). Sentence case. Please confirm this split is acceptable (alternative: polite plural everywhere).

## Doubts (term / key, English, choice, alternatives, why)

| Id / key | English | Choice | Alternatives | Why / doubt |
|---|---|---|---|---|
| fajr / prayer.fajr | Fajr | Sübh | Fəcr, İmsak | Sübh is the usual name in Azerbaijan; Fəcr is Arabic-influenced. |
| dhuhr / prayer.dhuhr, widget.prayer.dhuhrShort | Dhuhr / Zuhr | Zöhr | Günorta | Zöhr religious; Günorta colloquial (brief lists both). |
| asr / prayer.asr | Asr | Əsr | İkindi | Əsr chosen as the religious name; İkindi is colloquial/Turkish. |
| maghrib / prayer.maghrib | Maghrib | Məğrib | Axşam (namazı) | Axşam also used for the 29th/30th "evening" (Hilal Watch), so Məğrib avoids confusion. |
| banner.arc.maghribShort | Mghrb | Məğr. | Məğ. | ~5 chars slot; matched via glossary alt "Məğr". Check fit. |
| isha / prayer.isha | Isha | İşa | Xüftən | Xüftən is the traditional name; İşa used for consistency with Məğrib/Əsr. Dotted İ is uppercase-safe. |
| prayer.sunrise | Sunrise | Gün doğuşu | Günəş (name in some prayer calendars) | "Günəş" alone means "Sun". Contains 2 words; check narrow widgets/watch. |
| duha / prayer.duha, sunnah.duha.subtitle | Duha, Morning Prayer | Zühə; subtitle "Zühə namazı" | Duha, Qüşlük namazı | Unsure which is preferred. The subtitle repeats the name because "Səhər namazı" would be confused with Sübh. |
| tahajjud | Tahajjud | Təhəccüd | Təcəhhüd | Spelling varies. |
| qibla | Qibla/Qiblah | Qiblə | Qibləgah | One form throughout. watch.qibla.facing says "Qiblə istiqamətindəsiniz". |
| adhan | Adhan/Adhaan | azan | none | Standard word. Placeholders attach to "azan" (e.g. "%@ azanını"), never a suffix on a prayer name, to avoid broken suffix harmony. |
| suhoor | Suhoor | sahur | səhər yeməyi | "səhər yeməyi" also means ordinary breakfast, so sahur is primary. |
| iftar / ramadan | Iftar / Ramadan | iftar / Ramazan | | Standard. |
| hilal, crescent | Hilal, crescent | hilal for both | aypara, yeni ay | "aypara" is the crescent shape/symbol. "Hilal Watch" = "Hilal müşahidəsi". |
| moon-sighting / menu.moonSighting | Moon Sighting… | Ay müşahidəsi… | Ayın görünməsi | Check naturalness. |
| sunnah | Sunnah | sünnə | | Not "sünnət" (circumcision). "Sunni Sunnah fast" = "Sünni sünnə orucu". |
| makkah, qiblah.panel.makkah | Makkah, Makkah al-Mukarramah | Məkkə, Məkkə əl-Mükərrəmə | Məkkeyi-Mükərrəmə | Traditional Azerbaijani form Məkkeyi-Mükərrəmə fails the glossary substring (Məkkə); chose the hyphenless Arabic-style form. Native check needed. |
| ayyam-al-beed | Ayyam al-Beed | Əyyami-beyz | Ağ günlər | Spelling unverified. |
| arafah | Arafah | Ərəfə | Ərəfat | "Ərəfə günü" used. |
| eid-al-fitr / eid-al-adha / eid | | Ramazan bayramı / Qurban bayramı / bayram | | Standard Azerbaijani names. |
| tashriq | Tashriq | Təşriq | | Spelling unverified. |
| ashura, tasua | Ashura, Tasu'a | Aşura, Tasua | Təsua | Caferi context; Tasua spelling unverified. |
| laylat-al-baraah | Laylat al-Bara'ah | Bəraət gecəsi | Bəraət | Common Azerbaijani name for the night of 15 Şaban. |
| mabath | Mab'ath an-Nabi | Məb'əs günü | Peyğəmbərin Məb'əsi | Apostrophe/spelling unverified; "günü" added ("day of Məb'əs"). |
| months | | Məhərrəm, Rəcəb, Şaban, Şəvval, Zilhiccə | Şəban, Zülhiccə | Dates written "9 Zilhiccə" (day first, as in the English). |
| calc-mwl, calc-isna, calc-egypt, calc-karachi, calc-tehran, calc-umm-al-qura, calc-jafari | | Müsəlman Dünyası Liqası, Şimali Amerika İslam Cəmiyyəti (ISNA), Misir Ümumi Geodeziya İdarəsi, Karaçi İslam Elmləri Universiteti, Tehran Universiteti Geofizika İnstitutu, Üm əl-Qura Universiteti, Cəfəri | | Official Azerbaijani names do not exist to my knowledge; these are calques. "Survey" in the Egyptian authority rendered "Geodeziya" (geodetic survey): check. |
| asr-standard / asr.method.standard | Standard (Shafi'i/Maliki/Hanbali) | Standart (Şafei/Maliki/Hənbəli) | | School name spellings (Şafei, Maliki, Hənəfi, Hənbəli) unverified. |
| live-activity | Live Activity | Canlı fəaliyyət | | Apple has no Azerbaijani localisation; own rendering. "Dynamic Island" kept in English. |
| error.* / settings.launchAtLogin.* | System Settings paths | kept in English ("System Settings → General → Login Items", "Privacy & Security > Location Services") | | Apple has no Azerbaijani UI, so users see English or another language. |
| fasting.prohibited / "Fasting is forbidden today" | forbidden | "haramdır" | qadağandır | Faithful religious wording. Native check whether "haram" is acceptable in a banner. |
| Friday/Saturday warnings | discouraged | "tövsiyə olunmur" | məkruhdur | Neutral rendering; no ruling added. |
| compass.* | N S E W NE… | Şm, Cn, Şr, Qr; ŞmŞr, ŞmQr, CnŞr, CnQr | Ş, C, Ş, Q | Şimal and Şərq both start with Ş, so two-letter forms are needed; the diagonals are 4 characters (the comment asks 2-3). Check fit on watch/compass ring. |
| moon.phase.* | gibbous | qabarıq Ay | şişkin Ay | Term unverified. Popover forms "İlk dörd." / "Son dörd." abbreviate "dördlük". |
| hilal.criterion.* | Odeh, Yallop, HMNAO | unchanged | Odeh→Odə | Proper names, allowlisted in the shared file. |
| moveAlert.currentLocationFallback | your current location | hazırkı yer | | Inserted after "yeriniz:" in the alert text ("yeriniz: hazırkı yer"); slightly awkward but suffix-free. |
| calc/time words | min, km | dəq, km | | "dəq" is the usual abbreviation for dəqiqə. complication uses "sa"/"dəq". |
| Hijri/Gregorian words | Civil / Tabular | Mülki / Cədvəl üsulu | | Calendar variant names unverified. |

## Uppercase and the dotted/dotless I

Several labels are "shown uppercased" (popover headers, chip-tray headings, moon-phase captions). If the app uppercases with a non-Azerbaijani locale, "i" becomes "I" instead of "İ". Strings were chosen to avoid the affected letter where possible (Namaz, Vaxt, Səs, Bucaq, Haradan, Hara, Xəbərdarlıq tonları, Azan). Still affected: "Yeni" (popover.moon.new) and "Dolu"/"Azalan"/"Artan" (not affected). "Bütün səslər" is not affected. Explicit uppercase strings (NÖVBƏTİ, BAĞLA, DAYANDIR, NAMAZ VAXTIDIR) are written out with the correct İ/Ə. To verify: make sure `.textCase(.uppercase)` uses the selected locale or accept "YENI".

## Other judgement calls

- Digits stay ASCII; ordinals "29-cu" and "30-cu" (the hyphen suffix is correct after "iyirmi doqquz" and "otuz").
- "Hilal Watch tonight" and notification titles reuse the same phrase "Bu gecə hilal müşahidəsi".
- Percent and counts: `%arg dəqiqə` / `%arg günlük` used in both plural categories (az has one/other; nouns do not inflect after numerals).
- Hilal text (S-curve, HMNAO, Yallop, Odeh): technical astronomy phrasing, "işıq qövsü" (arc of light), "görünmə qövsü" (arc of vision), "bucaq dəqiqəsi" (arcminute), "Merkator proyeksiyası", "Efemerid". Native astronomy review recommended. "Her Majesty's" rendered "Britaniya Kral" (gender dropped).
- "Hi-res" rendered "Yüksək ayırdetmə".
- "Implemented by" rendered "Hazırlayan" (prepared by).
- Cognates: none needed; every value differs from English or is allowlisted in the shared file (HMNAO, Odeh, Yallop, Tehran, ISNA, MWL, Beta).
- Glossary matching: `alt` entries kept to unambiguous forms; "Məğr" (short form of Məğrib) and "MWL" were added as alts so abbreviated labels pass the gate.
- Everything is `needs_review`; not native-verified. Independent review is still required (WAVE_PROCEDURE step 6).
