import SwiftUI

struct ContentView: View {
    @StateObject private var dataService = DataService.shared
    @AppStorage("themeColor") private var themeColor = "green"
    
    var body: some View {
        TabView {
            TeamListView()
                .tabItem {
                    Image(systemName: "person.3.fill")
                    Text("Teams")
                }
            
            // TODO: Uncomment when RoutinesView is properly linked
            // RoutinesView()
            //     .tabItem {
            //         Image(systemName: "figure.cheerleading")
            //         Text("Routines")
            //     }
            
            TrackAttemptView()
                .tabItem {
                    Image(systemName: "plus.circle.fill")
                    Text("Track")
                }
            
            LeaderboardView()
                .tabItem {
                    Image(systemName: "list.number")
                    Text("Leaderboard")
                }
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gear")
                    Text("Settings")
                }
        }
        .accentColor(themeColorFromString(themeColor))
        .environmentObject(dataService)
    }
    
    private func themeColorFromString(_ colorString: String) -> Color {
        switch colorString {
        case "blue": return .blue
        case "purple": return .purple
        case "orange": return .orange
        case "red": return .red
        default: return .green
        }
    }
}

#Preview {
    ContentView()
}
