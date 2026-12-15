# 11 Privacy & Compliance (not legal advice; flag for a lawyer when stakes are high)

## Data inventory
- List personal data collected: field, purpose, legal basis/consent, where stored, who can access, shared with which processors (hosting, email, analytics, AI, payments), retention, deletion method.
- Minimize: don't collect what isn't needed (DOB, full address, government IDs, precise location).
- Sensitive data (health, financial, biometrics, children's, government IDs like Aadhaar/PAN) gets stronger controls: encryption, access logging, shorter retention. Aadhaar numbers must not be stored unless legally permitted; mask them.

## India – DPDP Act 2023 (and DPDP Rules)
- Clear notice in plain language (and in English/Indian languages where relevant) at collection: what data, purpose, rights, how to complain.
- Free, specific, informed consent with an easy withdraw option (as easy as giving it); consent records kept.
- Data principal rights: access summary, correction, erasure, grievance redressal (named contact, timely response), nominee.
- Reasonable security safeguards (encryption, access control, logging, backups) required by law.
- Personal data breach: notify Data Protection Board and affected users.
- Children (<18): verifiable parental consent; no tracking/behavioural ads targeting children.
- Erase data when purpose ends or consent withdrawn (unless law requires retention).
- Processors (vendors) under contract.

## EU/UK users – GDPR
- Lawful basis per purpose, privacy notice, DPAs with processors, records of processing, rights (access, erasure, portability, objection), 72h breach notification, international transfer mechanisms, cookie consent (ePrivacy) before non-essential cookies.

## Other common ones
- California (CCPA/CPRA) for US consumer apps at scale; PCI DSS when handling cards (stay SAQ A with hosted checkout); HIPAA for US health data (avoid unless prepared); RBI rules for payment data storage in India (use compliant gateways, no card storage).

## Cookies & tracking
- Banner with real reject option where required; no non-essential cookies/pixels (Meta Pixel, GA) before consent for EU users; document cookies.
- Analytics privacy-friendly options (Plausible/Umami self-hosted free, or GA with IP anonymization + consent mode).

## Website legal must-haves before publish
- Privacy policy (matches actual data practices and vendors).
- Terms & conditions.
- Cookie policy/banner if tracking cookies used.
- Refund/cancellation + shipping policy for e-commerce (also required by Indian payment gateways).
- Grievance officer / contact details (India).
- Accessibility basics are good practice.

## Data subject requests & deletion
- Self-serve or documented process for export and delete; deletion covers DB, storage, search indexes, analytics, email lists, backups (per retention), third-party processors.

## Security of personal data in practice
- Access to production data restricted to need-to-know, logged; no prod data on personal laptops; masked data in dev.
- Email marketing: opt-in, unsubscribe link, physical address where law requires.
