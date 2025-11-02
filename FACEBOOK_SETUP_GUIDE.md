# Facebook Posting Setup Guide

This guide will help you set up the Facebook posting feature to maximize engagement with images and videos.

## Features

- Post to Facebook with multiple images (up to 10)
- Post videos with engaging captions
- Built-in engagement tips and best practices
- Real-time authentication status
- Image preview and management
- Support for both personal profiles and Facebook Pages

## Setup Instructions

### 1. Create a Facebook App

1. Go to [Facebook Developers](https://developers.facebook.com/)
2. Click "My Apps" → "Create App"
3. Choose "Business" or "Consumer" type
4. Fill in the required information
5. Once created, note your **App ID** and **App Secret**

### 2. Get Access Tokens

#### For Personal Profile Posting:

1. Go to [Graph API Explorer](https://developers.facebook.com/tools/explorer/)
2. Select your app from the dropdown
3. Click "Generate Access Token"
4. Grant permissions: `pages_manage_posts`, `pages_read_engagement`, `publish_video`
5. Copy the **User Access Token**

#### For Facebook Page Posting (Recommended):

1. Follow the steps above to get a User Access Token
2. Go to [Access Token Tool](https://developers.facebook.com/tools/accesstoken/)
3. Find your page and click "Generate Token"
4. Copy the **Page Access Token**
5. Note your **Page ID** (visible in the token tool)

### 3. Configure the App

1. Launch the Funsite app
2. Tap "Connect" in the authentication section
3. Enter your credentials:
   - **Access Token**: Your User or Page Access Token
   - **Page Access Token** (optional): If posting to a page
   - **Page ID** (optional): Your Facebook Page ID

4. Tap "Save"

## How to Use

### Posting with Images

1. Enter your post text in the composer
2. Tap "Add Photos/Video"
3. Select up to 10 images from your library
4. Review the selected images in the preview
5. Tap "Post to Facebook"

### Posting with Video

1. Enter your post text with an engaging caption
2. Tap "Add Photos/Video"
3. Select a video from your library (recommended: under 2 minutes)
4. Tap "Post to Facebook"

### Best Practices for Engagement

The app includes built-in tips, but here are key recommendations:

#### Images
- Use high-quality images (1080x1080 for square, 1200x630 for landscape)
- Post 3-5 images for carousel posts
- Use bright, eye-catching visuals
- Include text overlays when relevant

#### Videos
- Keep videos under 2 minutes for best engagement
- First 3 seconds are critical - hook viewers immediately
- Use captions (many watch without sound)
- Include a clear call-to-action

#### Text Content
- Ask questions to encourage comments
- Use 1-2 relevant hashtags (avoid hashtag spam)
- Include emojis to increase visual appeal
- Keep text concise and scannable
- Add a clear call-to-action (CTA)

#### Timing
- Post during peak hours (1-3 PM, 6-8 PM)
- Weekdays typically perform better than weekends
- Test different times for your specific audience

## API Permissions Required

Make sure your access token has these permissions:

- `pages_manage_posts` - Required for posting to pages
- `pages_read_engagement` - For reading engagement metrics
- `publish_video` - Required for video uploads
- `user_posts` - For posting to personal timeline

## Troubleshooting

### "Not authenticated" error
- Verify your access token is valid
- Check token expiration (use long-lived tokens)
- Ensure required permissions are granted

### "Failed to upload" error
- Check your internet connection
- Verify image/video file size (max 4GB for videos)
- Ensure media formats are supported (JPEG, PNG for images; MP4, MOV for videos)

### "Invalid token" error
- Token may have expired - generate a new one
- Verify you're using the correct token type (User vs Page)
- Check if the app has proper permissions

## Security Notes

- **Never share your access tokens publicly**
- Use short-lived tokens for testing
- For production, implement proper OAuth flow
- Store tokens securely (consider using Keychain)
- Regularly rotate access tokens

## Technical Details

### Supported Media Formats

**Images:**
- JPEG, PNG
- Recommended: 1080x1080 (square) or 1200x630 (landscape)
- Max file size: 10MB per image
- Up to 10 images per post

**Videos:**
- MP4, MOV
- Max file size: 4GB
- Recommended duration: under 2 minutes
- Minimum resolution: 720p

### API Version

This app uses Facebook Graph API v18.0

### Rate Limits

- Personal accounts: 200 calls per hour
- Pages: Higher limits based on page size
- Video uploads: May take longer for processing

## Getting More Engagement

### Content Strategy
1. **Post Consistently**: 1-2 times per day
2. **Mix Content Types**: Alternate between images, videos, and text
3. **Engage Back**: Respond to comments quickly
4. **Use Analytics**: Track what works and iterate
5. **Test and Learn**: Try different formats and times

### Visual Best Practices
- Use high contrast for readability
- Include faces (increase engagement by 38%)
- Use the rule of thirds for composition
- Ensure mobile-friendly formatting
- Add captions to videos

### Caption Strategies
- Start with the most important information
- Use line breaks for readability
- Include a clear call-to-action
- Ask questions to spark conversation
- Use storytelling techniques

## Support

For issues with:
- **Facebook API**: Check [Facebook Developer Docs](https://developers.facebook.com/docs/graph-api)
- **App functionality**: Review error messages and logs
- **Permissions**: Visit [Facebook App Dashboard](https://developers.facebook.com/apps)

## Next Steps

After setup, consider:
1. Implementing analytics to track post performance
2. Adding scheduling functionality for optimal timing
3. Creating post templates for consistent branding
4. Integrating insights API for engagement metrics
5. Adding Instagram cross-posting support

---

**Remember**: Quality over quantity! Focus on creating valuable, engaging content rather than posting frequently.
