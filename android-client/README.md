# QGram Android client patch

This is a QGram adaptation patch for the licensed Telegram for Android upstream, pinned at `UPSTREAM_COMMIT`. The upstream project is distributed under GPL-2.0; preserve its copyright and license notices and provide corresponding source when distributing builds. QGram branding and independently operated service endpoints are configured in the patch.

## Local build

Clone `https://github.com/DrKLO/Telegram.git`, check out the pinned commit, and initialize recursive submodules. Apply `patches/qgram.patch.gz` (decompress and pass to `git apply`), install the Android SDK and NDK versions from upstream's README, set `QGRAM_API_ID` and `QGRAM_API_HASH` as environment variables, then run:

```sh
./gradlew :TMessagesProj_App:assembleAfatDebug
```

Never commit API credentials. A build with absent credentials may compile but cannot authenticate to QGram. An APK signed by the debug key is for development only; it is not a production release.
