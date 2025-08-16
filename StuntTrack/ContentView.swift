import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            TeamListView()
                .tabItem {
                    Image(systemName: "person.3.fill")
                    Text("Teams")
                }
            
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
        }
        .accentColor(.green)
    }
}

#Preview {
    ContentView()
}
