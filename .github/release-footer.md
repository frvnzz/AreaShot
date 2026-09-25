
## Install
1. Download the **.dmg** below, open it, and drag AreaShot into Applications.
2. AreaShot isn't notarized by Apple, so macOS blocks the first launch. Open **System Settings → Privacy & Security** and click **Open Anyway**, or run:
   ```sh
   xattr -dr com.apple.quarantine /Applications/AreaShot.app
   ```
3. The first capture may ask for **Screen Recording** permission. AreaShot uses it only for captures you start. It has no network access. If you're updating, you may need to grant the permission again.

**Requirements:** macOS 14 or later. Universal build for Apple silicon and Intel.

You can check your download against `SHA256SUMS.txt` with `shasum -a 256 -c SHA256SUMS.txt`.
