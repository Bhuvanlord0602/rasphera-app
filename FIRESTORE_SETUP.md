# Firebase Firestore Security Rules Setup

## Critical Issue: Login/Signup May Fail Due to Firestore Permissions

If you're seeing "login failed" or "signup failed" errors in the app, the most likely cause is **Firestore security rules blocking access**.

### How to Fix It

1. **Go to Firebase Console**: https://console.firebase.google.com
2. **Select your project**: "rasphera-f2f05"
3. **Navigate to Firestore Database**
4. **Click "Rules" tab** at the top
5. **Replace all the content** with the rules below:

```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    // Allow users to read/write their own user document
    match /users/{uid} {
      allow read, write: if request.auth.uid == uid;
    }
    
    // Optional: Allow authenticated users to read (but not write) other users
    // match /users/{document=**} {
    //   allow read: if request.auth != null;
    // }
  }
}
```

6. **Click "Publish"** button
7. **Wait for the rules to deploy** (usually takes 30 seconds to 1 minute)
8. **Test signup/login in the app again**

## What These Rules Do

- ✅ Users can create/update/delete their own user document (identified by their Firebase UID)
- ✅ Users can read their own user document to fetch their role
- ❌ Users cannot access other users' documents
- ✅ This allows signup to store the user's role in Firestore
- ✅ This allows login to fetch the user's role from Firestore

## Troubleshooting

If signup/login still fails after adding the rules:
1. Check the browser console in Firebase (Rules tab) for any errors
2. Ensure the rules are in "Publish" state (not draft)
3. Try logging out and back in from the app
4. Check app logs for specific error messages (look for "❌" prefixed messages)

## Current Authentication Configuration

- **Firebase Project ID**: rasphera-f2f05
- **Database Region**: asia-south1 (Mumbai)
- **Auth Method**: Email/Password
- **User Collection**: users
- **User Document Structure**:
  ```json
  {
    "email": "user@example.com",
    "role": "Family Member" | "Caregiver" | "Researcher/Admin",
    "createdAt": <server timestamp>,
    "displayName": ""
  }
  ```

## Next Steps After Fixing Rules

1. ✅ Test signup with a new email
2. ✅ Test login with that email
3. ✅ Verify role-based dashboard loads correctly
4. ✅ Test logout and re-login
