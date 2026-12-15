# 12 Mobile, Desktop, Extensions (OWASP MASVS)

## Mobile (React Native, Expo, Flutter, native)
- No secrets in the app: anything in the binary (incl. `EXPO_PUBLIC_*`, `.env` bundled, `google-services.json` beyond public config) is extractable. Proxy secret APIs through backend.
- Secure storage: Keychain (iOS) / Keystore + EncryptedSharedPreferences (Android); Expo `expo-secure-store`. Never tokens in AsyncStorage/SharedPreferences plain.
- TLS only (ATS on iOS, `cleartextTrafficPermitted=false` Android); certificate pinning for high-risk apps (with rotation plan).
- Deep links / universal links: validate params, no auth actions from links without confirmation; Android App Links verified; exported activities/services/receivers/providers minimal with permissions.
- WebViews: JS disabled unless needed, no `addJavascriptInterface` on untrusted content, `allowFileAccess` off, only load trusted origins.
- Release builds: debuggable off, logging stripped, obfuscation (R8/ProGuard) on, backup flags (`allowBackup=false` for sensitive apps).
- Biometrics tied to Keystore/Keychain keys, not just a boolean.
- Screenshots/app switcher masking for sensitive screens; clipboard not used for secrets.
- Server still enforces all auth/authz (the app can be modified).
- Tools: MobSF (free) static scan of APK/IPA.

## Electron / desktop
- `contextIsolation: true`, `nodeIntegration: false`, `sandbox: true`, no `enableRemoteModule`, strict CSP, `webSecurity` on.
- Preload exposes minimal, validated APIs via `contextBridge`; validate IPC sender and arguments.
- Don't load remote content in privileged windows; `setWindowOpenHandler` + `will-navigate` allowlists; `shell.openExternal` only for validated https URLs.
- Auto-update over HTTPS with signed updates; code signing for Windows/macOS; notarization on macOS.
- Keep Electron current; Electron fuses (disable RunAsNode, enable asar integrity) where possible.
- Local secrets in OS keychain (keytar/safeStorage), not plain JSON.
- Local-only apps (e.g. offline business tools): protect local DB files (OS permissions, optional encryption), validate imported files (CSV/Excel formula injection, zip bombs), safe update path.

## Python desktop / local tools
- No `pickle` of untrusted files, `yaml.safe_load`, safe Excel parsing (`openpyxl` with `defusedxml` installed), path traversal on file outputs, no shell=True, signed/packaged builds (PyInstaller false-positive AV handling), license file for distributed copies.

## Browser extensions
- Minimal permissions and host permissions; MV3; no remote code; validate messages from content scripts and web pages (`sender.origin`); no secrets in extension; CSP default.
