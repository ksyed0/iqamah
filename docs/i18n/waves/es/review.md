# Spanish (es) translation review: independent reviewer

**Verdict: needs fixes (minor).** The translation is good overall. It is idiomatic, uses consistent tuteo, keeps Islamic terms respectful and correctly transliterated, and has no secularising paraphrase. I checked placeholder parity mechanically on all 431 entries and found no mismatches. The es plural forms (one/many/other) are present, and "many" (%arg de minutos) is correct CLDR Spanish. There were two real defects and a set of register and wording fixes.

**Counts:** 431 entries reviewed. **2 MUST-FIX** issues (4 entries), **27 SHOULD-IMPROVE** entries, all applied (31 entries in `fixes.json`), **9 COULD-NOT-JUDGE**. Two glossary changes are in `glossary-fixes.json`.

Catalog short names: App = `iqamah/Localizable.xcstrings`, Core = `Packages/.../IqamahCore/.../Localizable.xcstrings`, Watch = `IqamahWatch/...`, Widget = `IqamahWidget/...`. Mirrored keys (`Adjustments` → Watch) are fixed under their source catalog only.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Adjustments` (+ `Reset adjustments`, `Reset all adjustments`) | App (mirrored to Watch) | Adjustments / Reset adjustments / Reset all adjustments | Ajustes / Restablecer ajustes / Restablecer todos los ajustes | Collides with `Settings` = "Ajustes". The Settings sheet has a section "Ajustes" inside "Ajustes", and "Restablecer todos los ajustes" reads as "reset all settings", which is a destructive misreading. | Ajustes de minutos / Restablecer ajustes de minutos / Restablecer todos los ajustes de minutos |
| `moon.phase.waningCrescent` | App | Waning Crescent | Creciente menguante | Self-contradictory ("growing waning"). The standard Spanish astronomy term is "Luna menguante", which pairs with the existing "Luna creciente". The translator chose this wording only to pass the glossary gate (see glossary-fixes). | Luna menguante |

## SHOULD-IMPROVE (all applied in fixes.json)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Display Size` | App | Display Size | Tamaño de pantalla | Means the physical screen size. The control is UI scale. | Tamaño de la interfaz |
| `Display size %lld percent` | App | Display size %lld percent | Tamaño de pantalla: %lld por ciento | same | Tamaño de la interfaz: %lld por ciento |
| `Decrease display size` | App | | Reducir el tamaño de pantalla | same | Reducir el tamaño de la interfaz |
| `Increase display size` | App | | Aumentar el tamaño de pantalla | same | Aumentar el tamaño de la interfaz |
| `Reset display size to default` | App | | Restablecer el tamaño de pantalla predeterminado | Same issue, and it reads as "reset the default screen size". | Restablecer el tamaño predeterminado de la interfaz |
| `29th` / `30th` | App | 29th / 30th | 29.º / 30.º | Spanish uses cardinals for days of the month. "29.º" reads as "twenty-ninth (rank)". | Día 29 / Día 30 |
| `Annual: Ashura (9+10 Muharram)` | App | | Anual: Áshura (…) | "Áshura" is a rare spelling. "Ashura" is the common Spanish form. | Anual: Ashura (9 y 10 de Muharram) |
| `Keep current` | App | Keep current | Mantener actual | Missing noun or article. | Mantener la actual |
| `Friday alone is discouraged…` | App | …Consider adding… | …Considera añadir… | "añadir" is Peninsular. LatAm uses "agregar". | …Considera agregar el jueves o el sábado. |
| `Saturday alone is discouraged…` | App | | …Considera añadir el viernes. | same | …Considera agregar el viernes. |
| `settings.language.reportIssue` | App | Report a translation issue | Informar de un problema de traducción | "Informar de" is Peninsular. | Reportar un problema de traducción |
| `betaNotice.message` | App | …by reporting anything… | …informando de cualquier cosa… | same | …reportando cualquier cosa que no parezca correcta. |
| `On launch, check … if you've moved.` | App | | Al abrir la app, comprueba tu ubicación… y ofrece… si te has movido. | "comprueba" reads as an imperative to the user, then the subject shifts to "ofrece". "comprobar" and "has movido" are Peninsular. | Al abrir la app, se verifica tu ubicación actual y se ofrece cambiar de ciudad si cambiaste de lugar. |
| `On launch, … more than 25 kilometers…` | App | | Al abrir la app, comprueba … y propone… | same | Al abrir la app, se verifica tu ubicación actual y se propone cambiar de ciudad si estás a más de 25 kilómetros de tu ciudad guardada. |
| `settings.launchAtLogin.error` | App | Try opening… | Prueba a abrir… | "Probar a" is Peninsular. | …Intenta abrir Configuración del Sistema → … |
| `Auto-enable during Ramadan` | App | | …durante Ramadán | Spanish normally uses the article with the month or season. | Activar automáticamente durante el Ramadán |
| `sunnah.duha.subtitle` | App | Morning Prayer | Oración de la mañana | Duha is the mid-morning prayer, and "de la mañana" could be confused with Fajr. | Oración de media mañana |
| `hilal.share.text` | App | …%2$@ of globe easily visible… | …%2$@ del planeta con visibilidad fácil… | Machine-literal. | Observación del hilal · %1$@ · fácilmente visible en el %2$@ del planeta · vía Iqamah |
| `error.citiesDatabaseNotFound` | Core | …contact support. | …contacta con soporte. | "contactar con" is Peninsular. | …Reinstala la app o comunícate con soporte. |
| `error.recovery.reinstall` | Core | Try reinstalling… contact support. | Prueba a reinstalar… contacta con soporte. | Same, plus "Prueba a". | Intenta reinstalar la app. Si el problema continúa, comunícate con soporte. |
| `error.recovery.locationRestricted` | Core | Contact your device administrator… | Contacta con el administrador… | same | Comunícate con el administrador de tu dispositivo… |
| `error.invalidAdjustment` | Core | (%2$@ to %3$@) | (%2$@ a %3$@) | Missing "de" in the range. | (de %2$@ a %3$@) |
| `notification.fasting.ramadanTomorrow.title` | Core | 🌙 Ramadan begins tomorrow | 🌙 Mañana comienza Ramadán | Needs the article. | 🌙 Mañana comienza el Ramadán |
| `notification.fasting.tomorrow.title` | Core | 🕗 Fasting tomorrow | 🕗 Ayuno mañana | Reads as "I fast tomorrow" or as a fragment. | 🕗 Mañana es día de ayuno |
| `watch.qibla.facing` | Watch | You're facing Qibla ✓ | Estás mirando hacia la Qibla ✓ | 30 characters is too long for the watch. | Frente a la Qibla ✓ |
| `widget.prayer.dhuhrShort` | Widget | Zuhr | Dhuhr | The comment asks for the short spelling for a narrow column, and Zuhr is already a glossary alt. | Zuhr |

That is 26 rows covering 27 entries; the 29th/30th row covers two keys.

## COULD-NOT-JUDGE (for a future native or es-419 reviewer; not changed)

1. **System Settings paths** (`settings.launchAtLogin.approvalInfo`, `.error`, `Approve in Login Items`, `error.locationServicesDenied`, `error.recovery.locationDenied`): I could not verify "Configuración del Sistema → General → Ítems de inicio" and "Privacidad y seguridad > Servicios de localización" against Apple's es-419 macOS/iOS strings. es-ES uses "Ajustes del Sistema" and "Localización". Check this on a device.
2. **App "Settings" = "Ajustes"**: the translator uses es-419 "Configuración del Sistema" for the OS but "Ajustes" for the app's own Settings, the watch "ajustes del Apple Watch" and "abre Ajustes". Apple es-419 calls Settings "Configuración". Consider switching every app-Settings string to "Configuración" for consistency. I did not do this because it is a broad change. The Adjustments collision fix above is needed either way.
3. **`banner.arc.maghribShort`** "Magrib": 6 characters against a hint of about 5. Needs a visual check under the arc dot. "Magr." would fit.
4. **`popover.moon.firstQuarter` / `lastQuarter`** "C. creciente" / "C. menguante": shown uppercased, about 12 characters against English "1ST QTR". May overflow the popover. Needs a layout check.
5. **`qiblah.panel.makkah`** "La Meca la Honrada": an acceptable rendering of al-Mukarramah. A native speaker may prefer "La Meca la Noble" or keeping "Makkah al-Mukarramah".
6. **Hijri month spellings**: "Rayab", "Shabán", "Dhu al-Hiyya" follow Spanish-adapted j→y, while "Shawwal", "Muharram", "Ja'fari", "Tahajjud" and "Fajr" stay in English transliteration. The mix is common in Spanish Muslim usage, but a native should settle it. I left all of these unchanged.
7. **`adhaan.name.tone_hero`** "Héroe": this matches Apple's tone name only if Apple es-419 uses "Héroe".
8. **`Notify me on Hilal Watch evening`** "Avisarme en el atardecer de observación del hilal": understandable but somewhat literal. I had no confident better phrasing.
9. **`Weekly schedule`** "Horario semanal": acceptable, though "horario" suggests times of day rather than chosen weekdays. "Días de ayuno semanales" might be clearer.

## Glossary choices (only where I disagree)

- **crescent**: keep the term "creciente", but add the alts "luna creciente", "luna menguante" and "menguante". The gate currently forces the contradictory "Creciente menguante" (see glossary-fixes.json).
- **ashura**: change the term to "Ashura" and keep "Áshura" as an alt.
- **maghrib**: the glossary note says "Magrib" was chosen "per project brief", but the brief's Magrib example is Indonesian, not Spanish. "Magrib" is still a plausible Spanish-community spelling, so I am not changing it. The rationale in the note should be corrected.
- All other terms (Fajr, Dhuhr, Asr, Isha, Qibla, adhan, Suhur, Iftar, Ramadán, hilal, hiyri, Sunna, La Meca, Arafat, Eid forms, chií/suní, school adjectives, method names, Actividad en vivo) are fine.

## Note on gates

`moon.phase.waningCrescent` = "Luna menguante" passes `check_catalogs.py --require-glossary` only once the crescent alts from glossary-fixes.json are merged. Apply both files together.
