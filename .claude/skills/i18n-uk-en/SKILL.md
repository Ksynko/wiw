---
name: i18n-uk-en
description: Ukrainian and English translations in WIW - i18next keys, Ukrainian plural forms, date and price formatting, email templates; Ukrainian is the default and fallback. Use whenever you add or change user-facing text, emails, dates, numbers or prices.
---

# Translations: Ukrainian and English (ADR-13)

- Ukrainian is the default and fallback language. English is the second one.
- Every UI string and every email exists in both languages. Hard-coded text in components is a bug.

## Frontend (i18next)

- `frontend/src/locales/uk.json` and `en.json` have the same keys. CI checks that the keys match.
- Keys describe meaning, not text: `gift.reserve.button`, not `ia_podaruiu_tse`.
- Ukrainian has four plural forms: `one`, `few`, `many`, `other` (1 подарунок, 2 подарунки, 5 подарунків, 1,5 подарунка). English has `one` and `other`.
- Dates, numbers and prices through `Intl` with the `uk-UA` or `en-GB` locale. Prices are formatted in the gift's currency: `1 299 ₴`.

## Backend

- Categories, statuses and price tiers are stored as codes (`electronics`, `wanted`, `small`) and translated in the UI.
- The API returns error codes, not ready-made text.
- Emails are Jinja2 templates for each language, formatted with Babel. The email language is the recipient's `users.locale`; for a guest, `guest_locale`.

## Not translated

User content: gift titles, notes, collection names.

## Ukrainian style

Natural Ukrainian, no calques: «Забронювати», not «Зробити бронювання». Address the user formally («ви»).
