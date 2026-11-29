# Hindi (hi) independent review

Reviewer: Claude (a different model from the translator), acting as a careful native-level reviewer. No native speaker was available. I formed these verdicts before reading `NOTES.md`.

## Verdict: needs fixes (now applied in `fixes.json`)

The translation is good overall. The register is polite आप, and the Urdu-derived Muslim vocabulary is used consistently with nukta: फ़ज्र, ज़ुहर, अस्र, मग़रिब, इशा, अज़ान, रोज़ा, इफ़्तार, सहरी, क़िब्ला. Fiqh terms are accurate: हराम for fasting on Eid and Tashriq, मकरूह for a lone Friday or Saturday fast. Placeholders and positional reordering are correct, and the danda is used throughout. The problems are:

- one religious-framing problem in the Hilal Watch feature name;
- two meaning errors (Duha subtitle, waning crescent);
- masculine forms addressing the user;
- one ungrammatical insert;
- System Settings path names that differ from Apple's own Hindi.

**Counts:** 431 entries reviewed. **Must-fix:** 21 entries in 6 issues. **Should-improve:** 17 entries applied. **Could-not-judge:** 10 items. **fixes.json:** 38 entries in total.

**Apple terms were verified this time.** I checked them against Apple's Hindi `.loctable` resources on this Mac, in `/System/Library/ExtensionKit`, `PrivateFrameworks` and `/System/Applications`. They do exist; the translator could not find them. Apple uses:

| English | Apple's Hindi |
|---|---|
| System Settings | सिस्टम सेटिंग |
| General | सामान्य |
| Login Items | लॉगइन आइटम |
| Open at Login | लॉगइन पर खोलें |
| Privacy & Security | गोपनीयता और सुरक्षा |
| Location Services | स्थान सेवा (singular) |
| Settings | सेटिंग |
| Live Activities | लाइव ऐक्टिविटी |
| Haptics | हैप्टिक |
| Done | पूर्ण |
| Appearance | प्रकटन |
| Version %@ | संस्करण %@ |
| Light / Dark | हल्का / गहरा |
| Not Now | अभी नहीं |
| Later | बाद में |
| Restart Now | अभी रीस्टार्ट करें |
| Share | शेयर करें |
| Cancel | रद्द करें |
| Save | सहेजें |
| Privacy | गोपनीयता |

CLDR (`Locale("hi_IN")`) formats 12-hour time as "दोप॰ 1:30" and gives किमी, so the existing choices there are fine.

## MUST-FIX (all applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Hilal Watch` | iqamah | Hilal Watch | हिलाल दर्शन | दर्शन is a Hindu devotional term (darshan of a deity), and चंद्र दर्शन is a named Hindu moon-sighting observance. That is wrong religious framing for an Islamic feature. Indian Muslims say रुयत-ए-हिलाल (as in the Markazi Ruyat-e-Hilal committees), which is already a glossary alt. | रुयत-ए-हिलाल |
| `Hilal Watch ›` | iqamah | Hilal Watch › | हिलाल दर्शन › | same | रुयत-ए-हिलाल › |
| `About Hilal Watch` | iqamah | About Hilal Watch | हिलाल दर्शन के बारे में | same | रुयत-ए-हिलाल के बारे में |
| `Open Hilal Watch` | iqamah | Open Hilal Watch | हिलाल दर्शन खोलें | same | रुयत-ए-हिलाल खोलें |
| `Notify me on Hilal Watch evening` | iqamah | Notify me on Hilal Watch evening | हिलाल दर्शन की शाम सूचना दें | same, and को is missing after शाम | रुयत-ए-हिलाल की शाम को सूचना दें |
| `main.hilalWatchTonight` | iqamah | Hilal Watch tonight | आज रात हिलाल दर्शन | same | आज रात रुयत-ए-हिलाल |
| `notification.hilal.title` | IqamahCore | Hilal Watch Tonight | आज रात हिलाल दर्शन | same | आज रात रुयत-ए-हिलाल |
| `hilal.share.text` | iqamah | Hilal Watch · %1$@ · … via Iqamah | हिलाल दर्शन · … | same | रुयत-ए-हिलाल · %1$@ · दुनिया के %2$@ हिस्से में आसानी से दिखता है · Iqamah के ज़रिए |
| `Local Sighting` | iqamah | Local Sighting | स्थानीय दर्शन | same | स्थानीय रुयत |
| `menu.moonSighting` | iqamah | Moon Sighting… | चाँद देखना… | This menu item opens the same window, so it should carry the same name. The bare infinitive is also awkward as a menu item. | रुयत-ए-हिलाल… |
| `sunnah.duha.subtitle` | iqamah | Morning Prayer | सुबह की नमाज़ | South Asian Muslims use "सुबह की नमाज़" for **Fajr**, an obligatory prayer. As a subtitle for Duha it gives the wrong meaning. | सुबह की नफ़्ल नमाज़ |
| `moon.phase.waningCrescent` | iqamah | Waning Crescent | घटता हिलाल | Hilal means only the new crescent that starts a month; a waning moon is never a hilal. | घटता अर्धचंद्र |
| `Have you moved?` | iqamah (watch mirror) | Have you moved? | क्या आप कहीं और चले गए हैं? | Masculine participle addressing the user. It should be gender-neutral. | क्या आपका स्थान बदल गया है? |
| `On launch, … offer to switch cities if you've moved.` | iqamah | (caption) | …जाँचें और अगर आप कहीं और चले गए हैं तो… | Masculine (चले गए). The imperative जाँचें also tells the user to check, but this caption describes what the app does. | ऐप खुलने पर आपका मौजूदा स्थान जाँचा जाएगा, और अगर यह बदल गया है तो शहर बदलने का सुझाव दिया जाएगा। |
| `On launch, … more than 25 kilometers from your saved city.` | iqamah | (tooltip) | …अगर आप … दूर चले गए हैं… | same | ऐप खुलने पर आपका मौजूदा स्थान जाँचा जाएगा, और अगर यह सहेजे गए शहर से 25 किलोमीटर से ज़्यादा दूर है तो शहर बदलने के लिए पूछा जाएगा। |
| `You appear to be in %@, ~%@ from %@. Switch?` | IqamahWatch | You appear to be in %1$@, ~%2$@ from %3$@. Switch? | आप %1$@ में लगते हैं, … | Masculine (लगते). | लगता है आप %1$@ में हैं, %3$@ से ~%2$@ दूर। बदलें? |
| `moveAlert.currentLocationFallback` | iqamah (watch mirror) | your current location | आपके मौजूदा स्थान | Inserted after the subject आप in both alerts, this produces the ungrammatical "आप आपके मौजूदा स्थान में हैं". Hindi needs the reflexive. | अपने मौजूदा स्थान |
| `settings.launchAtLogin.approvalInfo` | iqamah | …System Settings → General → Login Items. | …→ लॉगिन आइटम… | The comment asks for the path as macOS names it. Apple spells it लॉगइन आइटम. | Iqamah लॉगइन पर खुलने की अनुमति माँग रहा है। कृपया सिस्टम सेटिंग → सामान्य → लॉगइन आइटम में मंज़ूरी दें। |
| `settings.launchAtLogin.error` | iqamah | …System Settings → General → Login Items… | लॉगिन … लॉगिन आइटम | same | लॉगइन पर शुरू होना चालू नहीं हो सका: %@। Iqamah को चालू करने के लिए सिस्टम सेटिंग → सामान्य → लॉगइन आइटम खोलकर देखें। |
| `error.locationServicesDenied` | IqamahCore | …Privacy & Security > Location Services. | …> स्थान सेवाएँ… | Apple's pane name is स्थान सेवा (singular, every occurrence on disk). | …गोपनीयता और सुरक्षा > स्थान सेवा में स्थान सेवा चालू करें। |
| `error.recovery.locationDenied` | IqamahCore | …Privacy & Security > Location Services… | …> स्थान सेवाएँ… | same | सिस्टम सेटिंग खोलें, गोपनीयता और सुरक्षा > स्थान सेवा में जाएँ और Iqamah के लिए स्थान की अनुमति चालू करें। |

## SHOULD-IMPROVE (applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Approve in Login Items` | iqamah | Approve in Login Items | लॉगिन आइटम में मंज़ूरी दें | Apple spells it लॉगइन. | लॉगइन आइटम में मंज़ूरी दें |
| `Launch at Login` | iqamah | Launch at Login | लॉगिन पर खोलें | Apple's "Open at Login" is लॉगइन पर खोलें. | लॉगइन पर खोलें |
| `Start Iqamah automatically when you log in` | iqamah | … | लॉगिन करते ही… | spelling consistency | लॉगइन करते ही Iqamah अपने-आप शुरू करें |
| `error.locationServicesRestricted` | IqamahCore | Location services are restricted… | स्थान सेवाएँ प्रतिबंधित हैं | consistency with Apple's स्थान सेवा | इस डिवाइस पर स्थान सेवा प्रतिबंधित है। … |
| `error.recovery.locationRestricted` | IqamahCore | …enable location services. | स्थान सेवाएँ चालू करने… | same | स्थान सेवा चालू करने के लिए … |
| `Done` | iqamah | Done | हो गया | Apple's Hindi Done button is पूर्ण (243 occurrences). | पूर्ण |
| `Appearance` | iqamah | Appearance | दिखावट | Apple uses प्रकटन. | प्रकटन |
| `Version %@` | iqamah | Version %@ | वर्ज़न %@ | Apple uses संस्करण %@. | संस्करण %@ |
| `settings.language.fallbackNotice` | iqamah | …in this version… | इस वर्ज़न में | same | …इस संस्करण में… |
| `%@ · finished` | iqamah | %@ · finished | %@ · पूरा हुआ | The subject is an adhaan recording; अज़ान is feminine, and the sibling key uses चल रही है. | %@ · पूरी हुई |
| `sunnah.tahajjud.subtitle` | iqamah | Night Prayer | रात की नमाज़ | Isha can also be heard as "रात की नमाज़". Made parallel with the Duha fix. | रात की नफ़्ल नमाज़ |
| `moon.phase.waxingCrescent` | iqamah | Waxing Crescent | बढ़ता हिलाल | Parity with waning. The phase spans about 7 days, while hilal is only the first sighting. | बढ़ता अर्धचंद्र |
| `moon.phase.a11y` (one + other) | iqamah | %arg days old | %arg दिन की उम्र | Stiff. "5 दिन का (चाँद)" is the idiomatic form. | %arg दिन का |
| `qiblah.panel.from` | iqamah | From | से | A bare postposition used as a label above a value, and again in the "%1$@: %2$@, %3$@" VoiceOver template ("से: Delhi"). The translator flagged it too. | आपका स्थान |
| `qiblah.panel.to` | iqamah | To | तक | same | गंतव्य |
| `Tap to set adhaan for %@` | iqamah | Tap to set adhaan for %@ | …तय करने को टैप करें | colloquial; sibling strings use के लिए | %@ के लिए अज़ान तय करने के लिए टैप करें |
| `watch.qibla.facing` | IqamahWatch | You're facing Qibla ✓ | आप क़िब्ले की ओर हैं ✓ | Means "you are towards the Qibla". Facing is रुख़. | आपका रुख़ क़िब्ले की ओर है ✓ |

## COULD-NOT-JUDGE (for a future native reviewer)

1. **Mab'ath:** `Annual: 27 Rajab — Mab'ath an-Nabi` → मबअस (बेअसत-ए-नबवी). Indian Shia usage may prefer ईद-ए-मबअस. Sunnis popularly call 27 Rajab शब-ए-मेराज, but that is not what the source says.
2. **Civil / Tabular** Hijri options (सिविल / सारणीबद्ध). CLDR hi gives islamic-civil = "टैब्युलर, नागरिक" and islamic-tbla = "टैब्युलर, खगोलीय". Copying CLDR would label the app's "Tabular" as खगोलीय ("astronomical"), which is misleading, so I left both unchanged.
3. **Dynamic Island** → डायनैमिक आइलैंड. Not found in Apple's Hindi resources on this Mac.
4. **The Login Items path itself.** On macOS 15 and later the pane is "Login Items & Extensions" (Apple Hindi: लॉगइन आइटम और एक्सटेंशन). The English source says "Login Items", and I kept that for fidelity. This is a source-side question.
5. **Asr "Standard"** → मानक (शाफ़िई/मालिकी/हंबली), and bare मानक on the watch. Acceptable to me; a scholar may prefer जमहूर.
6. **Tasu'a caption** "शिया परंपरा: स्मरण का दिन". स्मरण is Sanskritic. Indian Shia may say यादगार or ग़म का दिन.
7. **Duha = चाश्त.** I agree, but a lay user may know only इशराक़ (a different prayer) or ज़ुहा.
8. **Short moon labels** (`popover.moon.*`: पहली चौ., आख़िरी चौ.). It is unclear whether the abbreviation चौ. is understood.
9. **Gibbous** → तीन-चौथाई चाँद. Descriptive; there is no everyday term.
10. **`Dismiss`** → हटाएँ (Apple uses ख़ारिज करें). Both are understandable, so I left it.

Also note, without changing anything: phrasing such as "हम … इस्तेमाल करेंगे" and "आपको फ़ायदा पहुँचे" is gender-neutral. I found no other gendered forms addressing the user.

## Glossary view (only where I disagree; see `glossary-fixes.json`)

- **`hilal`:** the term हिलाल is correct. The feature name must be रुयत-ए-हिलाल, not हिलाल दर्शन (reason above). The note is updated.
- **`moon-sighting`:** term changed to रुयत-ए-हिलाल so the menu matches the feature; चाँद देखना is kept as an alt.
- **`crescent`:** drop the alt नया चाँद, which means "new moon", a different phase and key. Moon phases use अर्धचंद्र.
- **`duha`:** drop the alt इशराक़. It is a different prayer and must not satisfy the gate.
- **`live-activity`:** the note now records that Apple's Hindi (लाइव ऐक्टिविटी) was verified.
- I agree with all the other terms: the prayer names, रमज़ान, सहरी, इफ़्तार, अज़ान, क़िब्ला, शब-ए-बरात, अय्याम-ए-बीज़, ज़ुल-हिज्जा, the method names and the Latin brand.

## Checks run on fixes.json

These were run in a scratchpad and change no repo file:

- The placeholder multiset is unchanged for every leaf.
- Plural one/other nodes are kept.
- The glossary §3 substring gate passes with 0 failures over the whole merged catalog (translations + fixes, glossary + glossary-fixes).
- No sentence-final "." was introduced.
- Mirrored keys are given once, under the catalog `work.json` lists them in.

## After reading NOTES.md

The translator had already flagged most of these as doubts: From/To, the menu infinitive, हिलाल for the crescent phases, दर्शन ("Sanskritic but understood"), and the unverified Apple terms. I disagree that दर्शन is only a register question: it is a religious-framing issue. On the Apple terms, the translator's memory was right for सिस्टम सेटिंग / सामान्य / सेटिंग / लाइव ऐक्टिविटी. It was wrong for लॉगिन (Apple: लॉगइन), स्थान सेवाएँ (Apple: स्थान सेवा) and Done/Appearance/Version.
