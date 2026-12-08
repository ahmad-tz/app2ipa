# TestFlight .app to .ipa converter

Repackage an installed iOS TestFlight application on macOS into an IPA-style archive for authorised mobile application security testing.

## 1. Request TestFlight access from the client

Ask the client to add your Apple Account (Apple ID) to the appropriate TestFlight tester group in App Store Connect and assign the UAT build to that group. External tester access is generally sufficient; developer access is not required. Alternatively, ask for a TestFlight invitation or redemption code, if available.

Ensure the client permits the iOS build to run on an Apple Silicon Mac. Not every iOS TestFlight build is available for installation on macOS.

## 2. Install the application on your MacBook

1. Install TestFlight from the Mac App Store.
2. Sign in with the Apple Account invited by the client.
3. Open the invitation link or redeem the supplied code in TestFlight.
4. Accept the invitation and install the UAT build.
5. Open Finder > Applications, or run `open /Applications` in Terminal.
6. Locate the application, e.g. `/Applications/MyApp.app`. Finder may hide the `.app` extension. Right-click and select **Show Package Contents** to inspect the bundle.

A wrapped iOS application typically contains `Wrapper/MyApp.app`. The script automatically locates this inner bundle, or accepts an unwrapped iOS bundle directly.

## 3. Convert the application

Save `app-to-ipa.sh` locally. In Terminal, navigate to the directory where you want the IPA to be created. For example, if the script is in Downloads:

```bash
cd ~/Downloads
chmod +x app-to-ipa.sh
./app-to-ipa.sh "/Applications/MyApp.app"
```

For names containing spaces, retain the quotation marks:

```bash
./app-to-ipa.sh "/Applications/My UAT App.app"
```

You can also type the script command followed by a space and drag the application from Finder into Terminal to insert its path.

The output is saved in the **current working directory**, not necessarily the directory containing the script. For example:

```bash
cd ~/Desktop
~/Downloads/app-to-ipa.sh "/Applications/MyApp.app"
```

This creates `~/Desktop/MyApp.ipa` (using the inner bundle name). Existing IPA files are not overwritten.

## 4. Verify the archive

```bash
unzip -t MyApp.ipa
unzip -l MyApp.ipa | head -30
```

Expected structure:

```text
MyApp.ipa
└── Payload/
    └── MyApp.app/
        ├── Info.plist
        ├── MyApp
        └── ...
```

The IPA may be submitted to static analysis tools such as MobSF, subject to tool compatibility.

## Requirements and limitations

- Apple Silicon Mac for running compatible iOS TestFlight builds; macOS built-in Bash, ditto, zip, unzip and PlistBuddy for conversion.
- Native macOS, Mac Catalyst and simulator bundles are not supported.
- This process does not decrypt FairPlay-encrypted binaries, re-sign the application, recover the original distribution IPA or guarantee installation on an iPhone.
- Request an unencrypted UAT IPA from the client if full binary analysis is required.
- Only use this workflow for applications you are authorised to assess. Treat UAT application artefacts as confidential.
