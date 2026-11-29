# French (fr) independent review

Reviewer: Claude (independent of the translator). Scope: all 431 entries in `work.json` (398 own entries + 33 mirrors) against `translations.json` and `glossary.json`. I formed every verdict before reading `NOTES.md`.

## Verdict: needs fixes (small)

The translation is good overall. It is idiomatic, neutral international French, uses "vous" throughout and is consistent. Typography is correct: U+00A0 before ":", U+202F before "? ; »" and after "«", and typographic apostrophes. Placeholders are intact and positional where reordered, and plural forms (one/many/other) are right everywhere. Literal digits are ASCII. Fiqh wording is faithful: "déconseillé" for singling out Friday or Saturday, "interdit" for the Eid and Tashriq fasts, with no softening. Apple terms match the strings in this Mac's fr.lproj. I re-checked `LoginItems.appex`, where CFBundleDisplayName "Login Items" is "Ouverture".

| Category | Count |
|---|---|
| MUST-FIX | 2 |
| SHOULD-IMPROVE (applied in fixes.json) | 7 |
| COULD-NOT-JUDGE | 10 |
| Entries changed in fixes.json | 9 |

The 33 mirror entries (Watch, LiveActivity and Widget copies) are not in `translations.json`. I assume the apply script copies them from their source catalog. All 33 source entries exist and were reviewed.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| moon.phase.a11y | iqamah | %1$@, %2$#@days@ (%arg days old) | %1$@, âgée de %arg jours | "âgée" is feminine and implicitly refers to "lune". %1$@ is often masculine ("Premier quartier, âgée de 7 jours", "Dernier croissant, âgée de…"), so the agreement is broken. | %1$@, âge : %arg jour / âge : %arg de jours / âge : %arg jours |
| sunnah.duha.subtitle | iqamah | Morning Prayer | Prière du matin | In French Muslim usage "la prière du matin" commonly means Fajr/Sobh, so the subtitle mislabels Duha (mid-morning, voluntary) as the obligatory dawn prayer. | Prière de la matinée |

## SHOULD-IMPROVE (applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| NEXT | iqamah | NEXT | SUIVANTE | "suivante" means "the following one", not "upcoming". It is also feminine but the badge can mark Sunrise ("Lever du soleil", masc.), as the translator noted. | À VENIR (gender-neutral, natural badge) |
| Day-before time | iqamah | Day-before time | Heure de la veille | Reads as "the time of the day before"; it is the time of the evening-before reminder. | Heure du rappel de la veille |
| Keep current | iqamah | Keep current | Garder l’actuelle | No antecedent on a lone button, so the feminine "l’actuelle" dangles. The alert is about location. | Garder la position actuelle |
| Time until %@: %@ | iqamah | Time until %1$@: %2$@ | Temps avant %1$@ : %2$@ | "Temps avant" is literal; idiomatic French is "temps restant avant". | Temps restant avant %1$@ : %2$@ |
| Time until next prayer | iqamah | Time until next prayer | Temps avant la prochaine prière | Same as above. | Temps restant avant la prochaine prière |
| Crescent visibility follows … (S-curve body) | iqamah | …at a shallow angle… | …ou à un angle faible… | French says "sous un angle faible" for an angle of view or incidence. | same sentence with "sous un angle faible" |
| Prayer haptics | IqamahWatch | Prayer haptics | Retour haptique de prière | "Retour haptique" is touch feedback. The toggle is for haptic alerts at prayer time, and Apple Watch French uses "Alertes haptiques". | Alertes haptiques des prières |

## COULD-NOT-JUDGE (for a future native reviewer)

1. **Souhour** (suhoor): the spelling is not standardised (Souhour / Sohour / Suhur / Shour). The choice is acceptable; a native should pick the community norm.
2. **qiblah.panel.makkah** "La Mecque la Noble": the comment glosses al-Mukarramah as "the Honoured". "La Mecque l’Honorée" or "la Vénérée" may be closer; all three are in use.
3. **prayer.sunrise** "Lever du soleil" (15 chars vs 7): check that it fits the medium widget and complication columns. The glossary alt "Chourouk" is shorter but less widely understood.
4. **widget.prayer.dhuhrShort**: the narrow column uses "Dhuhr" (5 chars). "Dohr" (4) is a common French spelling if width is tight.
5. **Tap wording**: iOS/Mac strings say "Appuyez" and the watch says "touchez". Both are Apple French, but a native may want one verb.
6. **notification.prayerTime.body / watchTitle** "C’est l’heure : %@" / "Heure : %@": these are terse but avoid the de/du/d’ elision problem. I agree with keeping them. The body is built from `PrayerID.displayName`, which may include Sunrise, so "l’heure de la prière : %@" would be wrong.
7. **Laylat al-Bara’a**: French-speaking Muslims often say "la nuit du 15 Chaabane"; the string already shows "15 Chaabane".
8. **Tachriq / Tasoua / Mab’ath du Prophète**: these are rare in French and the transliterations are reasonable. Shia readers may prefer "al-Mab’ath".
9. **watch.locationSetup.enableInSettings** "dans les réglages de la Watch": the exact watchOS French path (Réglages > Confidentialité et sécurité > Service de localisation) was not verified on disk.
10. **Live Activity** "Activité en direct": this is Apple's iOS French term from memory and was not verified on disk (the translator says the same).

## Glossary

I agree with every term choice in `glossary.json`, so there is no glossary-fixes.json. The main choices are the transliterated prayer names, Qibla, adhan (lowercase), Iftar, Aïd al-Fitr/al-Adha, Achoura, Chaabane/Chawwal/Mouharram/Dhou al-Hijja, Ligue islamique mondiale, hanafite/chaféite/malikite/hanbalite, chiite/sunnite and "Observation du Hilal". Two points only:
- **duha**: the term is fine, but its subtitle must not use "prière du matin" (see MUST-FIX).
- **moon-sighting**: "Observation du croissant…" in the menu differs from the feature name "Observation du Hilal", but it follows the English, which also differs. This is acceptable.

## Agreement with the translator's NOTES.md (read last)

The translator flagged NEXT/SUIVANTE (gender with Sunrise), Prayer haptics and the terse notification wording. I fix the first two and agree on the third. The translator did not flag the moon-age agreement or the Duha subtitle.
