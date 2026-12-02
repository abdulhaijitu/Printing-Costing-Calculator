# Privacy Policy — Printing Costing Calculator

**Effective date:** 2 December 2026
**Developer:** Creation Tech
**Contact:** hello@mahjitu.me

Printing Costing Calculator ("the App") helps printing businesses estimate job costs and produce PDF quotes. This policy explains what information the App handles and how.

## Summary

- The App works offline. It uses the internet only to check for a newer version and, if you choose, to download it (see "Update check" below). It does not send your data to us or to third parties.
- All information you enter stays on your device.
- Buying Pro happens in your web browser, not inside the App. The only thing the App passes to that page is an anonymous Device ID (see "Buying Pro" below).
- We do not collect personal data, usage analytics, crash reports, advertising identifiers, or location.
- The App contains no advertising and no third-party tracking SDKs.

## Information you enter in the App

You may choose to enter the following, which the App stores in a local database on your device only:

- **Company details:** your business name, address, phone number, and an optional logo image.
- **Rates and settings:** paper, printing, finishing and other cost rates you configure.
- **Estimates:** job details, quantities, and calculated costs you save.

This data is never transmitted off your device by the App. It is deleted when you clear the App's data or uninstall the App.

## Permissions and device features

- **Photos / media (logo selection):** when you choose to add a company logo, the App opens the system picker so you can select an image. Only the image you pick is read, and a copy is stored locally for use on your quotes. The App does not browse or upload your photo library.
- **Sharing PDFs:** when you tap "Share PDF", the App generates a quote PDF and hands it to the Android share sheet. Where the file goes (email, messaging app, cloud storage, printer) is entirely your choice and is governed by the privacy policy of the app you share it with.

The App does not request location, contacts, microphone, camera, or background permissions.

## Update check (internet)

- About once a day when you open the App, and whenever you tap "Check for update", the App fetches a small file (`https://pcc.ctweb.app/version.json`) that lists the latest version. This is a plain HTTPS request; it carries no Device ID, no account and no personal data. Our server may log the request's IP address and time as ordinary web‑server logs.
- If a newer version exists and you tap "Update", the App downloads the new APK from GitHub Releases (`github.com/abdulhaijitu/Printing-Costing-Calculator`), verifies its checksum, and opens the Android installer. Nothing is installed without you tapping "Install". GitHub's privacy policy applies to that download.
- The App uses the internet for nothing else.

## Buying Pro

- **Device ID:** the App derives a short code (for example `7K3F-Q9ZA`) from your device's Android ID using a one‑way hash. It cannot be turned back into the Android ID and is not linked to your name, phone number or account. License keys are tied to this code so a key works only on the phone it was bought for.
- **Payment page:** tapping "Buy Pro" opens `https://pcc.ctweb.app` in your browser with your Device ID. Payment is handled there by **BD Pay** (bdpayment.online), which collects the details it needs to process a bKash / Nagad / card payment under its own privacy policy. We receive from BD Pay only the transaction ID, the amount, and the Device ID and plan you chose.
- **What we keep:** for each purchase we store the transaction ID, Device ID, plan, amount and the issued license key on our server, so we can re‑issue your key if you lose it and to prevent duplicate charges. We do not receive or store your payment credentials.
- **Returning to the App:** the payment page offers an "Add to app" link (`pcc://activate`) that passes the license key back to the App. The App checks the key offline and does not connect to our server at any point.

## Children

The App is a business tool and is not directed at children under 13. We do not knowingly collect any information from children.

## Data security

Because your data stays on your device, its security depends on your device's own protection (screen lock, encryption, backups). We recommend keeping your device secured and backed up.

## Changes to this policy

If the App adds features that change how data is handled (for example, cloud backup), we will update this policy and change the effective date above before those features are released.

*2 December 2026: added the "Buying Pro" section for the Pro purchase flow introduced in version 1.2.0, and the "Update check" section for the in‑app update feature introduced in version 1.3.0.*

## Contact

Questions about this policy can be sent to: hello@mahjitu.me
