//
//  EngagementTips.swift
//  Funsite
//
//  Tips and best practices for maximizing Facebook post engagement
//

import Foundation

struct EngagementTips {
    
    // MARK: - Best Posting Times
    
    static let bestPostingTimes = [
        "Weekdays: 1 PM - 3 PM (highest engagement)",
        "Wednesday: 11 AM and 1-2 PM (peak day)",
        "Thursday & Friday: 1-2 PM",
        "Weekend: 12-1 PM on Saturday"
    ]
    
    // MARK: - Content Tips
    
    static let contentTips = [
        "📸 Use high-quality, eye-catching images (1200x630px recommended)",
        "🎥 Videos get 59% more engagement than other post types",
        "📝 Keep captions between 40-80 characters for best engagement",
        "❓ Ask questions to encourage comments",
        "😊 Use 1-2 relevant emojis to increase engagement by 57%",
        "🔗 Include a clear call-to-action (CTA)",
        "📊 Post consistently 3-5 times per week"
    ]
    
    // MARK: - Hashtag Strategy
    
    static let hashtagTips = [
        "Use 1-3 relevant hashtags (more can decrease reach)",
        "Mix popular and niche hashtags",
        "Create a branded hashtag for your content",
        "Research trending hashtags in your niche"
    ]
    
    static func getPopularHashtags(category: String) -> [String] {
        switch category.lowercased() {
        case "business":
            return ["#SmallBusiness", "#Entrepreneur", "#BusinessTips", "#Marketing", "#Success"]
        case "lifestyle":
            return ["#LifeStyle", "#DailyLife", "#Inspiration", "#Motivation", "#LifeGoals"]
        case "food":
            return ["#FoodPorn", "#Foodie", "#InstaFood", "#Delicious", "#FoodPhotography"]
        case "travel":
            return ["#Travel", "#Wanderlust", "#TravelPhotography", "#Explore", "#Adventure"]
        case "fitness":
            return ["#Fitness", "#Workout", "#HealthyLifestyle", "#FitnessMotivation", "#GymLife"]
        case "fashion":
            return ["#Fashion", "#Style", "#OOTD", "#FashionBlogger", "#InstaFashion"]
        case "tech":
            return ["#Technology", "#Tech", "#Innovation", "#Digital", "#TechNews"]
        default:
            return ["#Trending", "#Viral", "#Popular", "#MustSee", "#Amazing"]
        }
    }
    
    // MARK: - Video Tips
    
    static let videoTips = [
        "First 3 seconds are crucial - hook viewers immediately",
        "Keep videos under 2 minutes for best retention",
        "Add captions (85% watch without sound)",
        "Use vertical or square format (better mobile viewing)",
        "Include a thumbnail that stands out",
        "Post native videos (uploaded directly) for 10x more reach"
    ]
    
    // MARK: - Image Tips
    
    static let imageTips = [
        "Use bright, colorful images (get 24% more engagement)",
        "Include faces in photos (38% more likes)",
        "Optimal size: 1200x630px for link posts",
        "Use high contrast and clear subjects",
        "Avoid too much text (20% rule)",
        "Multiple images? Create a carousel (5-10 images)"
    ]
    
    // MARK: - Caption Templates
    
    static let captionTemplates = [
        "🎯 [Hook Question]\n\n[Main Content]\n\n[Call to Action]\n\n[Hashtags]",
        "💡 Did you know?\n\n[Interesting Fact]\n\n[How it relates to your content]\n\n[CTA]",
        "⚡ Quick Tip:\n\n[Valuable tip]\n\n[Why it matters]\n\n[Hashtags]",
        "🔥 [Bold Statement]\n\n[Explanation]\n\n[Personal story or example]\n\n[CTA]"
    ]
    
    // MARK: - Engagement Boosters
    
    static let engagementBoosters = [
        "Respond to comments within first hour (boosts algorithm)",
        "Tag relevant people/pages (increases reach)",
        "Share user-generated content",
        "Run polls and ask for opinions",
        "Use Facebook Stories for behind-the-scenes content",
        "Go live - live videos get 6x more engagement",
        "Cross-promote on other platforms"
    ]
    
    // MARK: - Analytics Tips
    
    static let analyticsTips = [
        "Track engagement rate (likes + comments + shares / reach)",
        "Monitor best performing content types",
        "Test different posting times",
        "A/B test captions and images",
        "Check Facebook Insights weekly",
        "Adjust strategy based on data"
    ]
    
    // MARK: - Helper Functions
    
    static func generateOptimizedCaption(topic: String, includeHashtags: Bool = true, category: String = "general") -> String {
        let hooks = [
            "🤔 Ever wondered about \(topic)?",
            "💡 Here's something interesting about \(topic)...",
            "🔥 You won't believe this about \(topic)!",
            "⚡ Quick tip about \(topic):",
            "🎯 The truth about \(topic):"
        ]
        
        let ctas = [
            "What do you think? Comment below! 👇",
            "Tag someone who needs to see this! 🏷️",
            "Save this for later! 📌",
            "Share if you agree! 🔄",
            "Double tap if you love this! ❤️"
        ]
        
        var caption = hooks.randomElement() ?? hooks[0]
        caption += "\n\n[Your main content here]\n\n"
        caption += ctas.randomElement() ?? ctas[0]
        
        if includeHashtags {
            let hashtags = getPopularHashtags(category: category)
            caption += "\n\n" + hashtags.prefix(3).joined(separator: " ")
        }
        
        return caption
    }
    
    static func getRandomTip() -> String {
        let allTips = contentTips + videoTips + imageTips + engagementBoosters
        return allTips.randomElement() ?? contentTips[0]
    }
    
    static func validateCaption(_ caption: String) -> (isOptimal: Bool, suggestions: [String]) {
        var suggestions: [String] = []
        let length = caption.count
        
        if length < 40 {
            suggestions.append("Caption is too short. Aim for 40-80 characters for best engagement.")
        } else if length > 200 {
            suggestions.append("Caption is long. Consider shortening for better mobile readability.")
        }
        
        if !caption.contains("?") && !caption.contains("!") {
            suggestions.append("Add a question or exclamation to increase engagement.")
        }
        
        let emojiPattern = "[\\p{Emoji}]"
        if caption.range(of: emojiPattern, options: .regularExpression) == nil {
            suggestions.append("Consider adding 1-2 relevant emojis to increase engagement by 57%.")
        }
        
        let hashtagCount = caption.components(separatedBy: "#").count - 1
        if hashtagCount == 0 {
            suggestions.append("Add 1-3 relevant hashtags to increase discoverability.")
        } else if hashtagCount > 5 {
            suggestions.append("Too many hashtags. Stick to 1-3 for best results.")
        }
        
        return (suggestions.isEmpty, suggestions)
    }
}

// MARK: - Post Categories

enum PostCategory: String, CaseIterable {
    case business = "Business"
    case lifestyle = "Lifestyle"
    case food = "Food"
    case travel = "Travel"
    case fitness = "Fitness"
    case fashion = "Fashion"
    case tech = "Tech"
    case general = "General"
    
    var icon: String {
        switch self {
        case .business: return "briefcase.fill"
        case .lifestyle: return "heart.fill"
        case .food: return "fork.knife"
        case .travel: return "airplane"
        case .fitness: return "figure.run"
        case .fashion: return "tshirt.fill"
        case .tech: return "laptopcomputer"
        case .general: return "star.fill"
        }
    }
}
