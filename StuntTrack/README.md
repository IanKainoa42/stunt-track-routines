# StuntTrack iOS App

A native iOS application for tracking CheerForce stunt routines, attempts, and deductions.

## Features

- **Team Management**: View and manage cheerleading teams
- **Attempt Tracking**: Log different types of stunt attempts (stunt, fall, bubble, tumble, touch, mess)
- **Performance Analytics**: Track hit rates, deductions, and performance metrics
- **Leaderboard**: Rank teams by various performance criteria
- **Real-time Updates**: SwiftUI-based interface with live data updates

## Project Structure

```
StuntTrack/
├── Models/
│   ├── Team.swift          # Team data model with stats
│   └── Attempt.swift       # Attempt tracking model
├── Views/
│   ├── TeamListView.swift      # List of all teams
│   ├── TeamDetailView.swift    # Detailed team information
│   ├── TrackAttemptView.swift  # Log new attempts
│   └── LeaderboardView.swift   # Team rankings
├── AppDelegate.swift       # App lifecycle management
├── SceneDelegate.swift     # Scene management for SwiftUI
├── ContentView.swift       # Main tab-based interface
└── Assets.xcassets/        # App icons and colors
```

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Getting Started

1. Open `StuntTrack.xcodeproj` in Xcode
2. Select your development team in the project settings
3. Build and run the project on a simulator or device

## Data Models

### Team
- `id`: Unique identifier
- `name`: Team name
- `hitRate`: Success percentage
- `totalDeductions`: Cumulative deductions
- `attempts`: Total number of attempts

### Attempt
- `id`: Unique identifier
- `teamId`: Reference to team
- `type`: Attempt type (stunt, fall, bubble, etc.)
- `deduction`: Point deduction (optional)
- `timestamp`: When the attempt occurred
- `notes`: Additional details (optional)

## Attempt Types

- **⭐ Stunt**: Successful stunt execution
- **💥 Fall**: Failed stunt with fall
- **🫧 Bubble**: Incomplete stunt
- **🤸 Tumble Touch**: Tumbling with touch
- **👆 Touch**: Minor contact
- **💩 Mess**: Other issues

## Future Enhancements

- Firebase integration for cloud data storage
- Push notifications for real-time updates
- Advanced analytics and reporting
- Team photo management
- Export functionality for competition reports

## Development Notes

This app is built using SwiftUI and follows modern iOS development patterns. The current implementation uses sample data, but it's designed to easily integrate with backend services like Firebase.

## License

This project is part of the CheerForce stunt tracking system.
