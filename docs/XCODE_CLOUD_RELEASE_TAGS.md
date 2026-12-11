# Xcode Cloud: build and upload only for release tags

**Goal:** the "TestFlight" Xcode Cloud workflow currently starts on every push to `develop` (start condition "Pushed code changes"), so even a docs-only merge such as #173 archives iOS and macOS and tries to deliver them. Change it to start only when you push a release tag.

The workflow lives in App Store Connect / Xcode, not in this repo, so the change is manual. Menu and field names below are from Xcode 27 as I remember them; if a label differs on your screen, the intent is the same.

## One-time change

1. Open `iqamah.xcodeproj` in Xcode.
2. Open the **Report navigator** (last icon in the navigator bar) and select the **Cloud** tab.
3. Right-click the **TestFlight** workflow and choose **Edit Workflow…** (or use the Xcode Cloud entry under the Product menu and pick **Manage Workflows…**).
4. Go to **Start Conditions**.
5. Click **+** next to **Start Conditions** and add **Tag Changes**.
6. Select the existing **Branch Changes** condition and delete the whole condition with the **trash icon** at the top right of its pane. Emptying its `develop` entry does not work: Xcode refuses to save a Branch Changes condition with no branch, and "Any Branch" would build on every push. Keep Branch Changes only if you also want builds on a release branch (see the optional step).
7. Set **Tag** to **Custom Tags**, click **+**, double-click the new entry and enter `prefix:v` so it reads "tags beginning with \"v\"" (matches `v1.9.0`, `v1.9.1`, …). Do **not** enter `v*`: it is stored as `prefix:v*`, a prefix match on the literal text `v*`, so no real tag ever matches and the workflow never starts.
8. Save the workflow.

Leave the **Actions** (Archive - iOS, Archive - macOS) and any **Post-Actions** (TestFlight delivery) unchanged.

## Releasing from then on

1. Merge the version bump to `develop` as you do now (like #169: `MARKETING_VERSION` and `CURRENT_PROJECT_VERSION` in the 14 app targets).
2. Make sure `develop` is green in GitHub Actions.
3. Tag the commit and push the tag:
   ```bash
   git checkout develop && git pull --ff-only origin develop
   git tag v1.9.0
   git push origin v1.9.0
   ```
4. Xcode Cloud starts a build for that tag. Watch it under Report navigator → Cloud → TestFlight, or in App Store Connect → Xcode Cloud.
5. When the build is processed, add it to a TestFlight group and run `docs/app-store/<version>/device-test-checklist.md`.

## Check on the first tagged run

- **Build number:** Xcode Cloud numbers its own builds, so the TestFlight build number may not equal `CURRENT_PROJECT_VERSION`. Look at the result in App Store Connect before you rely on it. Every bundle in an archive must still carry the same value (see `docs/LESSONS.md`, bundle versions).
- **Duplicate uploads:** do not also upload the same version and build by hand, or App Store Connect rejects the second one.
- **`Package.resolved`:** `iqamah.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved` must stay committed (PR #174). After any package change, commit the updated file or the archive fails with "a resolved file is required".

## Optional: also build on a release branch

Add a **Release Branch Changes** (or **Branch Changes** limited to `release/*`) start condition if you want a TestFlight build before tagging. Do not re-add a start condition on `develop`.

## Undo

Edit the workflow again, click **+** next to **Start Conditions**, add **Branch Changes** and set it to `develop`.
