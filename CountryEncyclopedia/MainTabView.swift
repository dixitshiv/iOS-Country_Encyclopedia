import SwiftUI

struct MainTabView: View {
    
    @Environment(ExploreViewModel.self) private var exploreViewModel
    @Environment(StatsViewModel.self) private var statsViewModel
    
    var body: some View {
        TabView {
            
            
            ExploreView()
                .tabItem {
                    Label("Explore", systemImage: "globe.americas.fill")
                }
            
            
            CompareView()
                .tabItem {
                    Label("Compare", systemImage: "arrow.left.arrow.right")
                }
            
            
            StatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
        }
        .tint(.indigo)
        
        .onChange(of: exploreViewModel.countries) { _, newCountries in
            statsViewModel.update(with: newCountries)
        }
    }
}
