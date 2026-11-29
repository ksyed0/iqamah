# pt-BR independent review

**Verdict: OK with minor fixes.** No MUST-FIX items. The translation reads as natural Brazilian Portuguese in the Apple "você" register. Religious terms are transliterated respectfully with no secularising paraphrase, placeholders are intact, and plural forms (one / many / other) are correct.

Counts: 431 entries reviewed (mirrors checked through their source keys). MUST-FIX 0, SHOULD-IMPROVE 11 (all applied in `fixes.json`), COULD-NOT-JUDGE 9, glossary disagreements 1 (`glossary-fixes.json`).

## MUST-FIX

None.

## SHOULD-IMPROVE (applied in fixes.json)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| moon.phase.waningCrescent | iqamah | Waning Crescent | Crescente minguante | To lay readers "crescente minguante" sounds like "waxing waning", a contradiction. The natural Portuguese phase name is "Lua minguante" (it pairs with "Lua crescente" for the waxing crescent). The translator flagged this one. | Lua minguante |
| Adjustments | iqamah (+ Watch mirror) | Adjustments | Ajustes | It collides with "Settings" = "Ajustes": the Ajustes sheet would contain a section that is also called "Ajustes". | Ajustes de horário |
| Display Size | iqamah | Display Size | Tamanho da tela | In pt-BR "tamanho da tela" means the physical screen size. This control scales the UI. | Tamanho da interface |
| Decrease display size | iqamah | Decrease display size | Diminuir tamanho da tela | Same as above ("make the screen smaller"). | Diminuir tamanho da interface |
| Increase display size | iqamah | Increase display size | Aumentar tamanho da tela | Same as above. | Aumentar tamanho da interface |
| Display size %lld percent | iqamah | Display size %lld percent | Tamanho da tela: %lld por cento | Same as above. | Tamanho da interface: %lld por cento |
| Reset display size to default | iqamah | Reset display size to default | Redefinir tamanho da tela para o padrão | Same as above. | Redefinir tamanho da interface para o padrão |
| Notify me on Hilal Watch evening | iqamah | Notify me on Hilal Watch evening | Avisar-me no entardecer da Observação do Hilal | The leading enclitic "Avisar-me" sounds European or stiff. Other toggles use a bare infinitive ("Avisar na noite anterior…"). | Avisar no entardecer da Observação do Hilal |
| Stop preview | iqamah | Stop preview | Interromper pré-visualização | Long for a chip-tray button. It is also inconsistent with "Stop" = "Parar" and with "Prévia" (beta notice). | Parar prévia |
| Prayer haptics | IqamahWatch | Prayer haptics | Resposta tátil das orações | watchOS pt-BR calls these "Alertas Táteis". "Resposta tátil" is the generic keyboard/touch feedback. | Alertas táteis das orações |
| watch.qibla.face | IqamahWatch | Face %1$.0f° %2$@ | Olhe para %1$.0f° %2$@ | "Olhe para" means "look at". The instruction is to turn your body toward the bearing. The translator also listed this alternative. | Vire-se para %1$.0f° %2$@ |

The placeholders in every replacement are unchanged.

## COULD-NOT-JUDGE (for a future native reviewer)

| key | current | question |
|---|---|---|
| Done | Concluir | Apple's pt-BR UI usually labels "Done" as "OK" (or "Concluído"). "Concluir" is correct but may not match the system. |
| qiblah.panel.makkah | Meca al-Mukarramah | This hybrid of the Portuguese city name and an Arabic epithet is unusual. Options are "Makkah al-Mukarramah" or "Meca, a Honrada". Which do Brazilian Muslims use? |
| notification.prayerTime.body / watchTitle | Chegou a hora: %@ / Hora: %@ | The colon avoids article and contraction problems with "Nascer do sol", which is defensible. "É hora de %@" / "Hora de %@" are more natural if Sunrise never reaches these strings. |
| colon pattern in VoiceOver labels ("Diminuir ajuste: %@", "Silenciar adhan: %@", "%1$@, ajuste: …") | as is | The same reasoning applies, and it is acceptable in speech. A native speaker may prefer "de %@" when only prayer names are injected. |
| Approve in Login Items / Launch at Login | Itens de Início / Abrir no início da sessão | The translator read these from macOS resources. I could not verify them independently. |
| Live Activity | Atividade ao Vivo | This matches my knowledge of Apple pt-BR, but neither of us verified it on disk. |
| qibla.visionOS.worldTrackingUnsupported | rastreamento do mundo | Apple's ARKit pt-BR term may be "rastreamento de mundo". |
| calc.method.egypt.name | Autoridade Geral Egípcia de Levantamento | "Agrimensura" or "Levantamento Topográfico" may be the established rendering. |
| adhan / suhoor spellings | Adhan, Suhoor | Brazilian communities also write Azan/Azã and Suhur/Sahur. Pick by community usage. |

I accept the plural `many` forms ("%arg de minutos"). CLDR pt `many` selects million multiples, where Portuguese uses "de".

## Glossary

I agree with all term choices except one:

- **crescent**: keep "crescente" for the hilal. For the moon phase, use "Lua minguante" (added as an alt in `glossary-fixes.json`) instead of "Crescente minguante".

## After forming my own verdicts, compared with the translator's NOTES.md

The translator flagged waningCrescent, watch.qibla.face and Display/Tela as doubts. I agree with changing all three; on Display I keep the section header "Tela" and change only the "size" strings. I agree with the translator's other flagged choices (Maghrib over Magrebe, Ramadã, Sunna, Caaba, Teerã, "dia de rememoração", "desaconselhado", "O jejum é proibido hoje", Observação do Hilal, Azimute).
