# OTP Authentication Setup Guide for SANTULAN

## Firebase Configuration Required

### 1. Enable Phone Authentication in Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your Rasphera project
3. Navigate to **Authentication** → **Sign-in method**
4. Click on **Phone** from the list
5. Toggle **Enable** to turn it on
6. Click **Save**

### 2. Android Configuration

#### Get SHA-1 Fingerprint:
```bash
# Run this command in your project directory
flutter run -v 2>&1 | grep "SHA1:"
```

Or:
```bash
cd android
./gradlew signingReport
```

#### Add to Firebase:
1. In Firebase Console → Project Settings
2. Go to **Your apps** section
3. Click on your Android app
4. Scroll down to **SHA certificate fingerprints**
5. Add the SHA-1 fingerprint from above

### 3. iOS Configuration

#### For iOS, you need to configure APNs (Apple Push Notification Service):
1. In Firebase Console → Project Settings
2. Go to **Cloud Messaging** tab
3. Upload your APNs certificate (`.p8` file from Apple Developer Account)

#### If you don't have APNs set up:
- Go to [Apple Developer Portal](https://developer.apple.com/account)
- Create an APNs key
- Download and upload to Firebase

**Note:** Without APNs, silent code delivery won't work on iOS, but users can still manually enter the OTP.

### 4. reCAPTCHA Configuration (Optional but Recommended)

Firebase provides built-in reCAPTCHA v3 for app verification:
- Android: Uses Google Play Services (automatic)
- iOS: Uses reCAPTCHA v3 (might show a prompt on first use)

## Implementation Details

### Features Included:

✅ **Phone Number Verification**
- Accepts phone numbers in international format (e.g., +91XXXXXXXXXX for India)
- Automatically formats if country code is missing

✅ **OTP Sending**
- 60-second timeout for OTP verification
- Firebase handles SMS delivery
- Automatic OTP retrieval on Android (when available)

✅ **OTP Verification**
- 6-digit OTP input
- Secure credential verification
- Creates user account and stores role in Firestore

✅ **Role Selection**
- Users select role during signup (Family Member, Caregiver, Researcher/Admin)
- Role is stored in Firestore for role-based routing

✅ **User Profile Creation**
- Stores user name, phone number, role, and creation timestamp in Firestore
- Updates Firebase Auth display name

### Security Features:

🔒 **Automatic Timeout**
- 60-second window to verify OTP
- Prevents brute force attacks

🔒 **Phone Number Validation**
- Only accepts valid international phone numbers
- Prevents invalid entries

🔒 **Firebase Security Rules**
- Ensure Firestore has proper security rules (see below)

## Firestore Security Rules

Add these rules to protect user data:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      // Users can only read/write their own data
      allow read, write: if request.auth.uid == userId;
    }
  }
}
```

## App Routes

- **Login**: `/login`
- **Email Signup**: `/signup`
- **OTP Signup**: `/otp-signup` ← New route
- **Forgot Password**: `/forgot-password`
- **Dashboard**: `/home`

## Testing

### Test OTP Codes

Firebase provides test phone numbers for development:

1. In Firebase Console → Authentication → Phone
2. In the **Test phone numbers and passcodes** section
3. Add test numbers with OTP codes

Example test credentials:
- Phone: +1 555-0123
- OTP: 123456

### Manual Testing

Use real phone numbers to test SMS delivery (may incur SMS charges).

## Common Issues & Solutions

### Issue: "Recaptcha ticket error"
**Solution:** 
- Ensure SHA-1 fingerprint is added to Firebase
- For iOS, ensure APNs is configured
- Wait 5 minutes after adding fingerprint for Firebase to sync

### Issue: "Too many requests"
**Solution:**
- Firebase limits OTP requests to 5 per phone number per day for free tier
- Upgrade to Blaze plan for higher limits
- Use test phone numbers for development

### Issue: "Unsupported region"
**Solution:**
- Some countries have restrictions on SMS services
- Contact Firebase support for regional issues
- Consider using email verification as fallback

### Issue: "No SMS received"
**Solution:**
- Verify phone number format (include country code)
- Check phone number isn't blocked by carrier
- Check Firebase Cloud Functions quota (if applicable)
- Use test phone numbers for immediate testing

## Production Deployment

### Before going live:

1. ✅ Upgrade to Blaze pricing plan (pay-as-you-go)
2. ✅ Configure iOS APNs certificate
3. ✅ Verify Android SHA-1 fingerprint
4. ✅ Set up Firestore security rules
5. ✅ Test with real phone numbers
6. ✅ Monitor SMS costs in Firebase Console
7. ✅ Set up Cloud Functions for additional security if needed

## SMS Costs

Firebase Phone Authentication pricing:
- Blaze plan: ~$0.01 per SMS (varies by country)
- Free tier: 10 SMS/day limit

Monitor usage in Firebase Console → Authentication → Phone.

## Additional Resources

- [Firebase Phone Auth Docs](https://firebase.flutter.dev/docs/auth/phone)
- [Flutter Firebase Plugin](https://pub.dev/packages/firebase_auth)
- [Firebase Security Rules](https://firebase.google.com/docs/firestore/security/get-started)
