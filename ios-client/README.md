# QGram iOS client

This client is an isolated QGram fork of Telegram-iOS. `UPSTREAM_COMMIT` pins the
licensed upstream source; `patches/qgram-ios.patch.gz` replaces phone
number authorization with QGram email-code sign-in, signup, TOTP/recovery code,
and the server-issued single-use MTProto ticket. It does not collect Telegram
credentials or ask for a seed phrase.

The `iOS device IPA` workflow builds an arm64 iPhone/iPad IPA for re-signing
with Sideloadly. It requires the registered QGram `QGRAM_API_ID` and
`QGRAM_API_HASH` repository secrets and fails rather than substituting unusable
credentials. It disables bundled extensions and legacy signing and removes the
compile-only provisioning profile before upload. The generated IPA must be
signed by Sideloadly with the installer's Apple account before installation;
notifications and other capabilities requiring Apple provisioning may be unavailable.

The simulator workflow is manual-only. No simulator, device launch, or tests are
run as part of the device build. A successful compilation does not establish that
sign-in, chats, or other runtime behavior work.
