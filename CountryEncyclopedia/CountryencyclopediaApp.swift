import SwiftUI

@main
struct CountryEncyclopediaApp: App {
    
    
    @State private var exploreViewModel = ExploreViewModel()
    @State private var compareViewModel = CompareViewModel()
    @State private var statsViewModel = StatsViewModel()
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(exploreViewModel)
                .environment(compareViewModel)
                .environment(statsViewModel)
        }
    }
}
