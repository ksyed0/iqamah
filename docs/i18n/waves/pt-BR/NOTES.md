# Brazilian Portuguese (pt-BR) translation notes

Translator: Claude. Every leaf is `needs_review`. Self-check: a scratch copy of the repo (catalogs, scripts, docs/i18n only) was merged with `apply_translations.py pt-BR` and `check_catalogs.py --lang pt-BR --require-glossary` exited 0 with no output; the real catalogs were not touched. `apply_translations.py pt-BR --check --require-complete` passes. 431 entries (mirrors written once).

## Decisions that apply everywhere

- **Region/register:** Brazilian Portuguese (pt-BR), "você" register as in Apple's pt-BR UI: infinitive or noun for buttons and toggles (Continuar, Salvar, Redefinir), imperative with você for instructions ("Toque para alterar", "Selecione uma cidade"). Sentence case.
- **Prayer names:** Fajr, Dhuhr, Asr, **Maghrib**, Isha (transliteration, as Brazilian Muslim communities and apps write them). Maghrib was chosen over "Magrebe" because "Magrebe" is the Maghreb region in Portuguese and would be ambiguous; "Magrebe" is kept as a glossary alt. Sunrise = "Nascer do sol". Widget short column keeps "Zuhr" (as in English); the day-arc label uses "Magh.".
- **Prepositions before prayer names:** a prayer name is injected via `%@` and may also be "Nascer do sol", so articles/contractions (do, da) are avoided: "Diminuir ajuste: %@", "Silenciar adhan: %@", "Chegou a hora: %@", "Hora: %@".
- **"at <time>":** Portuguese needs "às" vs "à" (1 o'clock), so times are joined with ":", " · " or parentheses ("até Fajr (5:12)", "Fajr: 5:12", "Maghrib: %@") instead of "às". Exception: "Iftar às" (label before the sunset time).
- **Plurals:** pt-BR categories `one` (0 and 1), `many` (million-scale, takes "de"), `other`. Minutes: "%arg minuto" / "%arg de minutos" / "%arg minutos"; days likewise. Signed counts keep the number in every form. `prayerRow.a11y.adjusted` is a plural group of full nouns; the abbreviation "min" is used in the plural-exempt keys (Iftar/Suhoor lead time, notifications), "%lldmin" and "%lldh %lldmin" on widgets (a bare "m" would read as metres in Portuguese).
- **Uppercase-styled strings:** CLOSE/STOP/NEXT/TIME FOR PRAYER become FECHAR / PARAR / PRÓXIMA / HORA DA ORAÇÃO. PRÓXIMA is feminine (próxima oração) and also marks Sunrise, where masculine would be needed.
- **Compass:** N S L O, NE NO SE SO (Portuguese uses L for Leste and O for Oeste).
- **Apple terms** read from this Mac (LoginItems, GeneralSettings, SecurityPrivacy extensions, `pt_BR`): Ajustes do Sistema, Geral, Itens de Início (Login Items; the same bundle names the toggle "Abrir no Início da Sessão"), Privacidade e Segurança, Serviços de Localização. The settings UI word "Settings" is "Ajustes" (Apple's iOS/macOS pt-BR term). "Atividade ao Vivo" (Live Activities) is from memory, not verified on disk; Dynamic Island, iPhone, Mac, Watch kept Latin.
- **Digits:** literal digits stay ASCII (25 km, 29, 30, 737, 3072 × 2304, 6 dias). Ordinals "29th/30th" became "29º/30º" (segment label) and "dia 29" in the evening labels.
- **Moon phases:** Quarto crescente / Quarto minguante / Lua cheia / Lua nova / Lua crescente / Gibosa crescente / Gibosa minguante / **Crescente minguante** (see table).

## Uncertain items

| id / key | English | Chosen | Alternatives / why unsure |
|---|---|---|---|
| maghrib | Maghrib | Maghrib | Magrebe (ambiguous with the Maghreb region); both used by Brazilian Muslims. |
| dhuhr / widget.prayer.dhuhrShort | Dhuhr / Zuhr | Dhuhr / Zuhr | Zuhr is used in the narrow widget column only; Brazilian Muslims use both spellings. |
| suhoor | Suhoor | Suhoor | Suhur / Sahur also circulate; kept as in English. |
| ramadan | Ramadan | Ramadã | Ramadan is also seen in Brazil; Ramadã is the dictionary spelling. |
| sunnah | Sunnah | Sunna | Suna / Sunnah also seen. |
| shaban/shawwal/muharram | Hijri months | Sha'ban / Shawwal / Muharram | Portuguese spellings (Chaabane, Xawal, Muarram) are not standardised; transliteration kept. |
| laylat-al-baraah / mabath / tasua / tashriq | Fiqh and observance names | transliterated | No Portuguese convention. |
| arafah | Day of Arafah | Dia de Arafah | Arafat is the place name in Portuguese; Arafah kept for the day. |
| kaaba | Ka'bah | Caaba | Standard Portuguese spelling. |
| calc.method.egypt.name | Egyptian General Authority of Survey | Autoridade Geral Egípcia de Levantamento | "Survey" could also be "Pesquisa Topográfica/Geodésica"; short form "Egípcio". |
| calc.method.tehran.* | Tehran | Teerã | Portuguese spelling; Tehran also seen. |
| asr.method.standard | Standard (Shafi'i/Maliki/Hanbali) | Padrão (Shafi'i/Maliki/Hanbali) | Many Brazilian sources say "escola Shafi'i" or "Majoritário"; Padrão mirrors the English. |
| moon.phase.waningCrescent | Waning Crescent | Crescente minguante | Natural Portuguese is "Lua minguante" / "Minguante côncava" (astronomical). Wording was forced to contain the glossary term "crescente". The reviewer may prefer "Lua minguante" and a glossary alt. |
| moon.phase.waxingCrescent | Waxing Crescent | Lua crescente | In common Portuguese "Lua crescente" is the whole waxing half; "Crescente" in the astronomical sense is the thin first phase. |
| popover.moon.firstQuarter / lastQuarter | 1st Qtr / 3rd Qtr | Q. cresc. / Q. ming. | Very short, shown uppercased (Q. CRESC., Q. MING.); abbreviations are a judgement call. |
| 29th / 30th, 29th Evening, Evening | Hilal Watch segments | 29º / 30º, Entardecer do dia 29, Entardecer | "Noite do dia 29" would be the alternative; entardecer reflects the sighting after sunset. |
| qiblah.panel.bearing | Bearing | Azimute | "Direção" or "Rumo" are plainer. |
| fasting banner keys | Fasting is forbidden today | O jejum é proibido hoje | Fiqh register; "proibido" kept, no softening. |
| Friday / Saturday alone | discouraged | desaconselhado | Fiqh term makruh ("reprovável"); neutral "desaconselhado" chosen. |
| Shia tradition: commemoration day | | dia de rememoração | "dia de comemoração" would sound celebratory for Tasu'a; flag for owner. |
| settings.launchAtLogin.* | Launch at Login | Abrir no início da sessão | Apple's pt_BR resource says "Início da Sessão"; Brazilian users often say "login" ("Abrir ao fazer login"). |
| Live Activity (Dynamic Island) | | Atividade ao Vivo (Dynamic Island) | From memory, not verified on disk. |
| watch.qibla.face | Face %1$.0f° %2$@ | Olhe para %1$.0f° %2$@ | "Vire-se para" is the alternative. |
| notification.prayerTime.body | It is time for %@ | Chegou a hora: %@ | "É hora de %@" is more natural but misreads for "Nascer do sol". |
| Display / Display Size | Display | Tela / Tamanho da tela | "Exibição" is possible; Apple's pt-BR uses Tela. |
| Hilal Watch | feature name | Observação do Hilal | "Vigília do Hilal" (watch as vigil) rejected; "Observação" matches sighting. |
| adhaan.name.tone_* | Alert tone names | Brisa suave, Sino de vidro, Herói, Ping suave, Toque leve | Apple's own tone names are not matched (Hero is "Herói" in Apple's list; others are unverified). |
| Adhan plural | Mute all adhaan | Silenciar todos os adhans | English uses a mass noun; "adhans" with s is an assumption. |
