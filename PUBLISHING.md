# Publishing Forb to the App Store

Follow these steps to submit **Forb** to the App Store.

---

## 1. Apple Developer Account

- Enroll at [developer.apple.com/programs](https://developer.apple.com/programs/) (**$99/year**).
- Wait for approval (usually 24–48 hours).

---

## 2. In Xcode: Signing & Capabilities

1. Open **`Forb.xcodeproj`** in Xcode.
2. Select the **Forb** target → **Signing & Capabilities**.
3. Check **Automatically manage signing**.
4. Choose your **Team** (your Apple Developer account).
5. Xcode will create the App ID and provisioning profile.

---

## 3. App Store Connect

1. Go to [appstoreconnect.apple.com](https://appstoreconnect.apple.com).
2. **My Apps** → **+** → **New App**.
3. Fill in:
   - **Platform:** iOS  
   - **Name:** Forb  
   - **Primary Language:** (e.g. English)  
   - **Bundle ID:** select **com.forb.app** (must match Xcode).  
   - **SKU:** e.g. `forb-001`  
   - **User Access:** Full Access (or as you prefer).

---

## 4. App Icon & Screenshots

- **App Icon:** In Xcode, open **Forb → Assets.xcassets → AppIcon** and add a **1024×1024** PNG (no transparency, no rounded corners).
- **Screenshots:** In App Store Connect, for each device size you support, add at least one screenshot (e.g. iPhone 6.7", 6.5").

---

## 5. App Store Listing (App Store Connect)

In your app’s **App Information** and **Version Information**:

- **Subtitle** (optional): e.g. “Your balance as a vibe.”
- **Description:** e.g.  
  “Forb shows your money as a single orb—no numbers, no charts. When you’re saving, it glows blue. When you overspend, it turns red and shakes. A financial vibe-check for 2026.”
- **Keywords:** e.g. budget, vibe, orb, finance, mood.
- **Category:** e.g. **Finance**.
- **Privacy Policy URL:** Required. Host a page that explains what data you collect (e.g. if you add bank linking later).
- **Age Rating:** Complete the questionnaire (for a finance app, typically 4+).

---

## 6. Archive & Upload

1. In Xcode, select **Any iOS Device (arm64)** (or a connected device)—not a simulator.
2. **Product → Archive**.
3. When the Organizer opens, select the archive → **Distribute App**.
4. Choose **App Store Connect** → **Upload**.
5. Follow the prompts (signing, options). Wait for the build to finish uploading.

---

## 7. Submit for Review

1. In App Store Connect, open your app → **TestFlight** or the **+** next to **iOS App** under the version.
2. Select the build you just uploaded.
3. Complete **What’s New**, **Export Compliance**, **Advertising Identifier** (if you don’t use ads, choose “No”), and any other required fields.
4. Click **Submit for Review**.

---

## 8. After Submission

- Review usually takes **24–48 hours**.
- You’ll get email about approval or rejection (with reasons).
- If rejected, fix the issues and upload a new build or update the metadata, then submit again.

---

## Checklist

- [ ] Apple Developer account active  
- [ ] Forb target in Xcode: Team set, signing works  
- [ ] App created in App Store Connect with Bundle ID **com.forb.app**  
- [ ] 1024×1024 app icon added in Assets  
- [ ] Screenshots added for required device sizes  
- [ ] Description, keywords, category, privacy URL, age rating filled in  
- [ ] Archive built with **Any iOS Device**  
- [ ] Build uploaded to App Store Connect  
- [ ] Version submitted for review  

Good luck with the launch.
