# Facebook Posting App - Complete Setup Guide

## 🎯 Quick Start Guide

This app allows you to post images and videos to Facebook with optimized captions and engagement tips to maximize views.

## 📋 Prerequisites

1. **Xcode** (15.0 or later) - Required to build and run the app
2. **Facebook Developer Account** - Free at [developers.facebook.com](https://developers.facebook.com)
3. **Facebook Page** - You need a Facebook Page to post to (not a personal profile)
4. **iOS Device or Simulator** - iOS 26.0+ or macOS 26.0+

## 🔧 Step-by-Step Setup

### Step 1: Facebook Developer Setup

#### 1.1 Create a Facebook App

1. Go to [Facebook Developers](https://developers.facebook.com/)
2. Click **"My Apps"** → **"Create App"**
3. Choose **"Business"** as the app type
4. Fill in:
   - **App Name**: "Funsite" (or your preferred name)
   - **App Contact Email**: Your email
5. Click **"Create App"**

#### 1.2 Add Required Products

1. In your app dashboard, click **"Add Product"**
2. Add **"Facebook Login"** → Click **"Set Up"**
3. Add **"Pages API"** (if available)

#### 1.3 Get Your App ID and App Secret

1. Go to **Settings** → **Basic**
2. Copy your **App ID** (you'll need this)
3. Click **"Show"** next to **App Secret** and copy it (you'll need this too)

#### 1.4 Generate Page Access Token

1. Go to [Graph API Explorer](https://developers.facebook.com/tools/explorer/)
2. Select your app from the dropdown
3. Click **"Generate Access Token"**
4. Select these permissions:
   - `pages_manage_posts`
   - `pages_read_engagement`
   - `pages_show_list`
5. Click **"Generate Access Token"** and authorize
6. Copy the generated token (this is your **Page Access Token**)

#### 1.5 Get Your Page ID

**Method 1: From Facebook Page**
1. Go to your Facebook Page
2. Click **"About"**
3. Scroll down to find **"Page ID"**

**Method 2: From Graph API Explorer**
1. In Graph API Explorer, paste this: `/me/accounts`
2. Click **"Submit"**
3. Find your page in the results and copy the **"id"** field

### Step 2: Configure the App

#### 2.1 Update FacebookManager.swift

Open `Funsite/FacebookManager.swift` and replace:

```swift
private let appId = "YOUR_FACEBOOK_APP_ID"
private let appSecret = "YOUR_FACEBOOK_APP_SECRET"
```

With your actual values:

```swift
private let appId = "123456789012345"  // Your App ID
private let appSecret = "abc123def456..."  // Your App Secret
```

#### 2.2 Update Info.plist

Open `Funsite/Info.plist` and replace:

```xml
<key>FacebookAppID</key>
<string>YOUR_FACEBOOK_APP_ID</string>
```

With:

```xml
<key>FacebookAppID</key>
<string>123456789012345</string>  <!-- Your App ID -->
```

Also update:

```xml
<key>CFBundleURLSchemes</key>
<array>
    <string>fbYOUR_FACEBOOK_APP_ID</string>
</array>
```

To:

```xml
<key>CFBundleURLSchemes</key>
<array>
    <string>fb123456789012345</string>  <!-- fb + Your App ID -->
</array>
```

### Step 3: Build and Run

1. Open `Funsite.xcodeproj` in Xcode
2. Select a target device (iPhone 15 Simulator recommended)
3. Press **⌘R** or click the **Play** button to build and run
4. Wait for the app to launch

### Step 4: Connect to Facebook

1. In the app, tap **"Connect"** button
2. Enter your **Page Access Token** (from Step 1.4)
3. Enter your **Page ID** (from Step 1.5)
4. Tap **"Connect"**
5. You should see **"Connected to Facebook"** ✅

## 📱 How to Use the App

### Creating Your First Post

1. **Select Category**: Choose a category (Business, Lifestyle, Food, etc.)
2. **Write Caption**: 
   - Type your message
   - Or tap the ✨ magic wand for AI-generated suggestions
   - Follow the tips that appear below
3. **Add Media**:
   - Tap **"Add Media"**
   - Select photos or videos from your library
   - You can select up to 10 images or 1 video
4. **Review**: Check the engagement tip at the bottom
5. **Post**: Tap **"Post to Facebook"** 🚀

### Tips for Maximum Engagement

#### 📸 Image Posts
- Use high-quality, bright, colorful images
- Optimal size: 1200x630 pixels
- Include faces (38% more likes!)
- Multiple images? Post 5-10 as a carousel

#### 🎥 Video Posts
- First 3 seconds are crucial - hook viewers!
- Keep under 2 minutes
- Add captions (85% watch without sound)
- Use vertical or square format

#### ✍️ Captions
- **Sweet spot**: 40-80 characters
- Ask questions to boost comments
- Use 1-2 emojis (57% more engagement!)
- Add 1-3 relevant hashtags
- Include a call-to-action

#### ⏰ Best Posting Times
- **Weekdays**: 1-3 PM
- **Best day**: Wednesday at 11 AM or 1-2 PM
- **Weekend**: Saturday 12-1 PM

## 🔍 Troubleshooting

### "Not Authenticated" Error
- ✅ Check your Access Token is valid
- ✅ Token might have expired - generate a new one
- ✅ Verify you have the correct permissions

### "Failed to Post" Error
- ✅ Check internet connection
- ✅ Verify Page ID is correct
- ✅ Ensure media files aren't too large (< 10MB)
- ✅ Check your Facebook Page settings allow API posting

### Media Not Loading
- ✅ Grant photo library permissions in iOS Settings
- ✅ Restart the app after granting permissions

### Build Errors in Xcode
- ✅ Make sure you're using Xcode 15.0+
- ✅ Clean build folder: **⌘⇧K**
- ✅ Rebuild: **⌘B**

### Token Expired
Facebook tokens expire! To get a new one:
1. Go back to Graph API Explorer
2. Generate a new token with the same permissions
3. Update it in the app

## 🎓 Advanced Tips

### Making Tokens Last Longer

By default, tokens expire in 1-2 hours. To get a long-lived token:

1. Use this Graph API call:
```
GET /oauth/access_token?
  grant_type=fb_exchange_token&
  client_id={app-id}&
  client_secret={app-secret}&
  fb_exchange_token={short-lived-token}
```

2. This gives you a token that lasts 60 days

### Scheduling Posts

Currently, the app posts immediately. To schedule:
- Use Facebook's native scheduling in Creator Studio
- Or modify the app to use the `scheduled_publish_time` parameter

### Analytics

Track your post performance:
1. Go to your Facebook Page
2. Click **"Insights"**
3. Monitor engagement, reach, and views
4. Adjust your strategy based on data

## 📊 Engagement Optimization Checklist

Before posting, check:
- [ ] Caption is 40-80 characters
- [ ] Includes 1-2 emojis
- [ ] Has a question or call-to-action
- [ ] Uses 1-3 relevant hashtags
- [ ] Images are high-quality and bright
- [ ] Videos have captions
- [ ] Posting at optimal time
- [ ] Content matches your category

## 🔒 Privacy & Security

- **Tokens**: Never share your access tokens
- **App Secret**: Keep your app secret private
- **Permissions**: Only grant necessary permissions
- **Data**: This app doesn't store any data permanently

## 📚 Additional Resources

- [Facebook Graph API Documentation](https://developers.facebook.com/docs/graph-api)
- [Facebook Marketing API](https://developers.facebook.com/docs/marketing-apis)
- [Facebook Page Insights](https://www.facebook.com/business/help/794890670645072)
- [Best Practices for Facebook Posts](https://www.facebook.com/business/help/200000840044554)

## 🆘 Need Help?

1. Check the troubleshooting section above
2. Review Facebook's [Platform Terms](https://developers.facebook.com/terms)
3. Check your app's status in Facebook Developer Console
4. Verify all permissions are granted

## 🎉 You're Ready!

Your app is now configured and ready to help you create engaging Facebook posts that get more views! 

**Pro Tip**: Use the "More Tips" button in the app to see all engagement strategies.

---

**Happy Posting! 🚀**
