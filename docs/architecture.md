# REF HUB — MVP architecture

Status: implementation draft, 2026-11-27

## Product rules
- REF HUB is an earning-task service, not a bank-product directory.
- A participant chooses tasks voluntarily and may skip products they already have.
- A task's participant reward is separate from any bank bonus paid directly by the bank.
- A click/redirect is not proof of a bank application, completed condition, approval, or payout.
- Banks independently handle applications, eligibility, condition checks, and their own bonuses.
- Do not publish a referral URL unless the specific program permits the intended distribution channel.
- Example payouts (500/500/400 RUB) are illustrative only; do not treat them as approved tariffs.
- No guaranteed earnings or completion-time promises.

## Current deployment
- Static frontend: GitHub Pages, `https://grigorijaricin-lang.github.io/ref-hub/`
- Repository: `grigorijaricin-lang/ref-hub`
- Frontend is currently a demo using browser localStorage. It is not a production registration system.
- No real participant data is to be entered into the demo.

## Planned components
1. Public task catalog: reads only published offers.
2. Registration endpoint: validates Telegram username, creates participant record and six-digit participant ID.
3. Redirect endpoint: records participant, offer, timestamp and redirect request, then redirects to the partner URL.
4. Admin area: protected by server-side authentication; manages offers and participant records.
5. PostgreSQL database: source of truth for participants, offers and click events.
6. Manual reconciliation: bank outcomes are not inferred from clicks; any later confirmation workflow must be based on verifiable partner reporting.

## Data model
- participants: internal UUID, unique six-digit public ID, Telegram username, consent evidence/version, status, timestamps.
- offers: title, partner, description, participant reward (nullable until approved), partner URL, publication status, terms review date.
- click_events: participant, offer, event timestamp, event type; event type means only that REF HUB recorded a click or redirect request.

## Security rules
- Enable row-level security on all tables.
- Never put database service-role keys or admin secrets in frontend code or GitHub.
- Public visitors may read published offers only.
- Participant creation and click logging must go through server-side functions; no anonymous direct table writes.
- Admin mutations require authenticated admin authorization on the server.
- Minimize personal data. Telegram username is treated as personal data.
- Do not use a non-Russian database region for real Russian participant personal data until localization and legal requirements have been checked.
- This migration is a schema draft for test/development only. Do not load real personal data.

## Launch gates
Before real registrations:
- Confirm database hosting region and primary storage location meet applicable Russian localization requirements.
- Review operator status, legal basis, privacy notice, separate consent, retention/deletion process and Roskomnadzor notification obligations.
- Check each partner program's referral-link distribution rules and current terms.
- Configure HTTPS, admin authentication, backups, logging and access controls.
- Test registration, ID uniqueness, duplicate Telegram handling, click/redirect logging and admin access with synthetic data only.
