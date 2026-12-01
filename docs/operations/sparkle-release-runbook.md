# Sparkle Release Runbook

## 1. Goal
- Ship every release with three artifacts: `.dmg`, update `.zip`, and `appcast.xml`.
- Ensure appcast + update archive signatures are valid before publishing.

## 2. Key Management

### 2.1 Generate keys (one-time)
```bash
./scripts/fetch_sparkle_tools.sh 2.9.0 build/sparkle-tools
build/sparkle-tools/bin/generate_keys --account "<team-or-project-account>"
```

`generate_keys` prints the public key. Set it as:
- GitHub Actions secret: `SPARKLE_PUBLIC_ED_KEY`
- Build-time env: `KOTOTYPE_SPARKLE_PUBLIC_ED_KEY`

### 2.2 Export private key for CI (secure channel only)
```bash
build/sparkle-tools/bin/generate_keys --account "<team-or-project-account>" -x /secure/path/sparkle_private.key
```

Store the file content in GitHub Actions secret:
- `SPARKLE_PRIVATE_ED_KEY`

Rules:
- Never commit private keys.
- Keep encrypted backups.
- Restrict who can read/update CI secrets.

## 3. Local Validation Flow

```bash
make build-server
cd KotoType
swift build -c release
KOTOTYPE_BUILD_CONFIG=release \
KOTOTYPE_SPARKLE_PUBLIC_ED_KEY="<public-key>" \
KOTOTYPE_SPARKLE_FEED_URL="http://127.0.0.1:8000/appcast.xml" \
./scripts/create_app.sh
./scripts/create_update_zip.sh
KOTOTYPE_SPARKLE_PRIVATE_ED_KEY="$(cat /secure/path/sparkle_private.key)" \
KOTOTYPE_SPARKLE_DOWNLOAD_URL_PREFIX="http://127.0.0.1:8000/" \
GENERATE_APPCAST_BIN="../build/sparkle-tools/bin/generate_appcast" \
SIGN_UPDATE_BIN="../build/sparkle-tools/bin/sign_update" \
./scripts/generate_appcast.sh
./scripts/create_dmg.sh
```

## 4. Local Distribution Smoke Test

```bash
cd KotoType
python3 -m http.server 8000
```

In another terminal:
```bash
curl -fsS http://127.0.0.1:8000/appcast.xml > /tmp/kototype-appcast.xml
curl -I -fsS http://127.0.0.1:8000/KotoType-$(./scripts/version.sh).zip
```

## 5. Signature Verification

```bash
cd KotoType
../build/sparkle-tools/bin/sign_update --verify \
  --ed-key-file /secure/path/sparkle_private.key \
  appcast.xml
```

Then verify enclosure signature from `appcast.xml` against update zip:
```bash
ZIP_SIGNATURE="$(python3 - <<'PY'
import xml.etree.ElementTree as ET
root = ET.parse('appcast.xml').getroot()
for node in root.iter():
    if node.tag.endswith('enclosure'):
        for k, v in node.attrib.items():
            if k.endswith('edSignature'):
                print(v)
                raise SystemExit(0)
raise SystemExit(1)
PY
)"
../build/sparkle-tools/bin/sign_update --verify \
  --ed-key-file /secure/path/sparkle_private.key \
  "KotoType-$(./scripts/version.sh).zip" \
  "${ZIP_SIGNATURE}"
```

## 6. Release From a Tag

From a clean checkout of the approved commit on `main`, run `make check-local`.
Record the tested SHA, macOS version, commands, and results before tagging.
Choose an unused tag `v<VERSION>.<build>` whose prefix matches `VERSION` in that
commit. Increase the build number for successive releases of the same version.
For example, after `v1.0.0.104`, the next `1.0.0` release could use `v1.0.0.105`.

With `tag` set to the approved tag and `commit` set to the tested SHA, push that tag:

```bash
git tag -a "$tag" -m "KotoType ${tag#v}" "$commit"
git push origin "refs/tags/$tag"
```

**Build and Release** checks out the commit from the new tag's push event,
builds with the locked dependencies, and transcribes a short sample through
the standalone and bundled backends. Before publication it checks the Sparkle
key pair, the key embedded in the app, and the appcast and ZIP signatures. The
release contains the DMG, update ZIP, and `appcast.xml`.

Once the release completes, check the three published assets and their SHA-256
digests in GitHub, and confirm that the `releases/latest/download/appcast.xml`
feed points to the new ZIP. Run **Verify Release Assets** manually to repeat the
Sparkle checks against the published assets. For public-site changes, dispatch
**Deploy GitHub Pages** separately from `main`.
