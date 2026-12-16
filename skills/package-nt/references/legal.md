## Legal launch risks

Seven checks for risks that are visible in a codebase. This is a screen, not legal advice: it finds where the code creates exposure and what to change, and says when a lawyer is needed. Law text and dates below were checked on 2026-12-16; if a date matters to the launch, check it again.

**Run it** inside the Phase 1 gate, or alone with `/package-nt legal`. Alone, report the table and stop; do not run the other gate items.

**Read-only.** Flag, never edit. Each fix is given as the exact change for the user to make.

### Method

1. **Read the product first:** what it collects, whether it has accounts, payments, marketing mail, uploads or AI features, and who it serves (countries, ages). Look at signup forms, the HTML head, dependency manifests, mail templates, checkout and environment variable names.
2. **For each check, decide whether it applies**, then give one answer:
   - **Found** — `path:line`, what happens there, the exact change.
   - **Not found** — name what was searched.
   - **Does not apply** — name the fact that rules it out.
   - **Cannot tell** — the code does not show it (audience, revenue, a registration, a contract). Put all such questions to the user in one message.
3. **Search beyond first-party code:** tags injected by a tag manager, third-party widgets, mail templates held at the provider. A hosted template or tag manager you cannot read is **Cannot tell**, never **Not found**.

**Severity:** Found on a check that applies → blocker, with two exceptions: DPDP findings before May 2027 and the DMCA question are nice-to-haves. Cannot tell → listed as an open question, not a blocker.

### 1. Children (COPPA, US; DPDP, India)

- **COPPA applies** when the service is directed to children under 13, or the operator actually knows it collects personal information from one (15 U.S.C. § 6502). A missing age gate on a general-audience tool is **not** a finding by itself.
- **Look for:** signup collecting birth date or age with no branch for under-13s; child-directed copy, art or content with analytics or ad SDKs and no parental consent.
- **Fix:** collect nothing from a child before verifiable parental consent, or make the age screen neutral (no default, no hint of the passing answer) and block the account. The amended COPPA Rule has applied since 2026-04-22.
- **India differs:** a child is anyone under 18 (check 7).

### 2. Third-party fonts and assets (GDPR, EU)

- **Applies** when the operator is established in the EU, offers goods or services to people there, or monitors their behaviour (GDPR Art. 3). That a page is reachable from the EU is not enough; if targeting is unclear, **Cannot tell**.
- **Look for:** `fonts.googleapis.com`, `fonts.gstatic.com`, `use.typekit.net`, other CDNs, in HTML, CSS `@import`, JS font loaders and framework config. Confirm against the deployed page's request list.
- **Why:** the visitor's IP goes to the provider, which needs a lawful basis; a Munich regional court awarded damages for Google Fonts in 2022 (LG München I, 3 O 17493/20).
- **Fix:** self-host the files (vendor the WOFF2, or the framework's local font loader).

### 3. Session replay, chat widgets and pixels (CIPA, California)

- **Applies** when California visitors can load the page.
- **Found** means the tool starts before consent or records inputs unmasked. A tool that waits for consent and masks inputs is **Not found**. Whether a given tool is unlawful interception turns on facts courts weigh case by case (Penal Code § 631); say so.
- **Look for:** session replay (FullStory, Hotjar, LogRocket, Microsoft Clarity, PostHog or Sentry replay, rrweb), third-party chat widgets, ad pixels.
- **Fix:** load only after consent; mask all inputs and sensitive text; name the vendor in the privacy notice.

### 4. Marketing mail (CAN-SPAM, US)

- **Applies** to commercial mail. Transactional mail (receipts, password resets) is treated differently; mail that mixes both is judged by its main purpose.
- **Look for:** campaign, newsletter, drip and re-engagement templates and send calls; an unsubscribe link and a valid physical postal address in each; true From and routing details; a subject line that matches the content; a notice that it is an advertisement unless the recipient opted in; an opt-out that keeps working for 30 days after sending; unsubscribes honoured by the send path.
- **Fix:** add both to the shared footer; add a suppression check before each send; honour requests within 10 business days (15 U.S.C. § 7704). Add `List-Unsubscribe` headers for mailbox providers.

### 5. Subscriptions (California auto-renewal law)

- **Applies** to a paid plan that renews, including a free trial that turns paid, sold to Californians.
- **Look for:** the checkout component: price, billing period, renewal and how to cancel, shown next to the button; an express, affirmative consent to the renewal terms themselves (a separate unticked box is the clear way to do it, not the only lawful one); an online cancel path for online sign-ups; renewal and price-change notices.
- **Fix:** put the terms in visible text beside the button, capture that consent and store when it was given, add an in-account cancel. Amendments in force since 2025-07-01 require express affirmative consent to the renewal terms (Bus. & Prof. Code § 17602).

### 6. AI transparency (EU AI Act, Article 50)

- **Applies** to AI features that EU users reach. Duties differ: the **provider** (who builds or offers the system) must disclose AI interaction and mark generated output; the **deployer** (who uses it) must disclose deepfakes, emotion recognition, biometric categorisation and some public-interest text. Say which role the product has. Exceptions include interaction that is obviously with AI, assistive editing that does not substantially change the input, and public-interest text under human editorial responsibility. Article 50 has applied since 2026-08-02; secondary sources report that marking of generated content has until 2026-12-02 for systems already on the market then.
- **Look for:** chat or voice features that do not say the user is talking to AI; generated images, audio, video or text published without a machine-readable mark; emotion recognition or biometric categorisation; deepfakes without a label.
- **Fix:** say it is AI at first contact; mark generated output (metadata or watermark); label deepfakes. A use that may be high-risk or prohibited (hiring, credit, education, health, biometrics) → **Cannot tell**, send to a lawyer.

### 7. Personal data of people in India (DPDP Act, 2023)

- **Applies** to digital personal data processed in India, or outside India when offering goods or services to people in India (§ 3).
- **Dates:** the DPDP Rules 2025 bring most duties into force eighteen months after 13 November 2025, so **May 2027**. Before then, report findings as nice-to-haves with that date; from then, blockers.
- **Look for:** a consent step without a plain notice of what is collected and why (§ 5); no way to withdraw consent as easily as it was given (§ 6); no way to get a summary of one's data (§ 11); no correction or erasure on request, or grievance contact (§§ 12–13); data kept after its purpose ends and no law requires it (§ 8); no breach notification path (§ 8); under-18 users without verifiable parental consent, or any tracking, behavioural monitoring or targeted ads aimed at them (§ 9).
- **Fix:** notice beside consent, a withdraw control, an access summary, correct and erase, and a contact in settings, erasure when the purpose ends, a written breach step, and for children consent first and no tracking.

### Also ask: user uploads (DMCA, US)

- **Applies** when users upload content that others can see.
- **Ask:** is a designated agent registered in the US Copyright Office directory, and is the contact on the site? Code cannot show registration.
- **Why:** without it the service loses the safe harbour (17 U.S.C. § 512(c)(2)); it is not a breach by itself. A registration expires after three years unless renewed.
- **Fix:** register at copyright.gov/dmca-directory, publish the agent's contact, add a takedown path.

### Report

One table: check · applies (why) · answer · where (`path:line`) · fix. Then the open questions. End with: "A screen, not legal advice. It covers these items only; GDPR duties beyond third-party assets and session tools (lawful basis, notice, processors, rights, retention, transfers) were not assessed."
