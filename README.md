# Funsite - Facebook Media Posting App

A powerful SwiftUI iOS/macOS application for posting images and videos to Facebook with built-in engagement optimization tips.

## Features

### 🚀 Core Functionality
- **Multi-Media Support**: Post single or multiple images, or videos to Facebook
- **Smart Caption Editor**: Real-time caption validation and suggestions
- **Category-Based Posting**: Choose from 8 content categories with optimized hashtags
- **Media Preview**: Preview selected photos and videos before posting
- **Engagement Tips**: Built-in best practices for maximizing views and engagement

### 📱 User Interface
- Clean, modern SwiftUI design
- Intuitive media picker with thumbnail previews
- Real-time caption character count and validation
- Category selector with icons
- Progress indicators for posting status

### 💡 Engagement Optimization
- **Best Posting Times**: Recommendations for optimal posting schedules
- **Caption Templates**: Pre-built templates for high engagement
- **Hashtag Strategy**: Category-specific hashtag suggestions
- **Content Tips**: Video and image optimization guidelines
- **Analytics Tips**: Track and improve your content performance

## Setup Instructions

### 1. Facebook Developer Setup

1. Go to [Facebook Developers](https://developers.facebook.com/)
2. Create a new app or use an existing one
3. Add the **Facebook Login** and **Pages API** products
4. Get your **App ID** and **App Secret**
5. Generate a **Page Access Token** for your Facebook Page:
   - Go to Graph API Explorer
   - Select your app
   - Select your page
   - Request permissions: `pages_manage_posts`, `pages_read_engagement`
   - Generate token

### 2. Configure the App

1. Open `FacebookManager.swift` and update:
   ```swift
   private let appId = "YOUR_FACEBOOK_APP_ID"
   private let appSecret = "YOUR_FACEBOOK_APP_SECRET"
   ```

2. Open `Info.plist` and update:
   ```xml
   <key>FacebookAppID</key>
   <string>YOUR_FACEBOOK_APP_ID</string>
   
   <key>CFBundleURLSchemes</key>
   <array>
       <string>fbYOUR_FACEBOOK_APP_ID</string>
   </array>
   ```

### 3. Build and Run

1. Open `Funsite.xcodeproj` in Xcode
2. Select your target device (iOS Simulator or physical device)
3. Build and run (⌘R)

## Usage Guide

### Connecting to Facebook

1. Launch the app
2. Tap **"Connect"** in the authentication section
3. Enter your **Page Access Token** and **Page ID**
4. Tap **"Connect"** to authenticate

### Creating a Post

1. **Select Category**: Choose the content category that best fits your post
2. **Write Caption**: 
   - Type your caption or tap the magic wand icon for AI-generated suggestions
   - Follow the real-time validation tips for optimal engagement
3. **Add Media**:
   - Tap **"Add Media"** to select photos or videos
   - Select up to 10 images or 1 video
   - Preview and remove media as needed
4. **Review Tips**: Check the engagement tip for best practices
5. **Post**: Tap **"Post to Facebook"** to publish

### Maximizing Engagement

#### Best Posting Times
- **Weekdays**: 1 PM - 3 PM (highest engagement)
- **Wednesday**: 11 AM and 1-2 PM (peak day)
- **Thursday & Friday**: 1-2 PM
- **Weekend**: 12-1 PM on Saturday

#### Caption Best Practices
- Keep captions between 40-80 characters for best engagement
- Ask questions to encourage comments
- Use 1-2 relevant emojis (increases engagement by 57%)
- Include a clear call-to-action (CTA)
- Add 1-3 relevant hashtags

#### Video Tips
- First 3 seconds are crucial - hook viewers immediately
- Keep videos under 2 minutes for best retention
- Add captions (85% watch without sound)
- Use vertical or square format for mobile viewing
- Post native videos for 10x more reach

#### Image Tips
- Use bright, colorful images (24% more engagement)
- Include faces in photos (38% more likes)
- Optimal size: 1200x630px for link posts
- Use high contrast and clear subjects
- Multiple images? Create a carousel (5-10 images)

## File Structure

```
Funsite/
├── FunsiteApp.swift           # App entry point
├── ContentView.swift          # Main UI with posting interface
├── FacebookManager.swift      # Facebook API integration
├── MediaPicker.swift          # Photo/video picker component
├── EngagementTips.swift       # Engagement optimization data
├── Info.plist                 # App configuration & permissions
└── Assets.xcassets/           # App icons and assets
```

## API Integration

### Facebook Graph API Endpoints Used

- **POST /feed**: Text-only posts
- **POST /photos**: Single or multiple image posts
- **POST /videos**: Video posts

### Supported Media Formats

- **Images**: JPEG, PNG (recommended: 1200x630px)
- **Videos**: MP4, MOV (max 2 minutes recommended)

## Permissions Required

- **Photo Library Access**: To select images and videos
- **Internet Access**: To communicate with Facebook API
- **Facebook Permissions**:
  - `pages_manage_posts`: Post to your Facebook Page
  - `pages_read_engagement`: Read engagement metrics

## Troubleshooting

### Common Issues

1. **"Not Authenticated" Error**
   - Verify your Access Token is valid
   - Check token hasn't expired
   - Ensure you have the correct permissions

2. **"Failed to Post" Error**
   - Check your internet connection
   - Verify Page ID is correct
   - Ensure media files aren't too large (< 10MB recommended)

3. **Media Not Loading**
   - Grant photo library permissions in Settings
   - Restart the app after granting permissions

4. **Build Errors**
   - Ensure you're using Xcode 15.0 or later
   - Clean build folder (⌘⇧K) and rebuild

## Requirements

- **iOS**: 26.0+
- **macOS**: 26.0+
- **visionOS**: 26.0+
- **Xcode**: 15.0+
- **Swift**: 5.0+

## Privacy & Security

- Access tokens are stored in memory only (not persisted)
- No user data is collected or stored
- All communication with Facebook uses HTTPS
- Photo library access is only used for media selection

## Future Enhancements

- [ ] OAuth authentication flow
- [ ] Post scheduling
- [ ] Analytics dashboard
- [ ] Multiple account support
- [ ] Draft saving
- [ ] Image editing tools
- [ ] Video trimming
- [ ] Story posting
- [ ] Instagram cross-posting

## Support

For issues or questions:
1. Check the troubleshooting section
2. Review Facebook Developer documentation
3. Verify your app permissions in Facebook Developer Console

## License

This project is for educational and personal use. Ensure compliance with Facebook's Platform Terms and Developer Policies when using this app.

---

**Made with ❤️ using SwiftUI**
