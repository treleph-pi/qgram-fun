# QGram iOS client

This client is an isolated QGram fork of Telegram-iOS. `UPSTREAM_COMMIT` pins the
licensed upstream source; `patches/qgram-ios.patch.gz` replaces phone
number authorization with QGram email-code sign-in, signup, TOTP/recovery code,
and the server-issued single-use MTProto ticket. It does not collect Telegram
credentials or ask for a seed phrase.

The GitHub Actions workflow builds and boots an unsigned iOS Simulator app. A
simulator artifact is a development build, not an IPA or a signed distribution.
Signing is intentionally absent until QGram has lawful Apple signing credentials. The simulator workflow uses a compile-only placeholder team identifier so upstream project generation can analyze its profile target; it is not an Apple signing credential and the build disables code signing.

Repository Actions secrets `QGRAM_API_ID` and `QGRAM_API_HASH` supply the
registered QGram client credentials. If absent, the workflow uses compile-only
development values; that artifact cannot sign in and must not be published as a
working client. The UI smoke checks the first-run QGram login screen only; it
does not prove an authenticated account or chat sync.
