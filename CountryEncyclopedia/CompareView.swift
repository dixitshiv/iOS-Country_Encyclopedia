import SwiftUI

struct CompareView: View {
    
    @Environment(CompareViewModel.self) private var viewModel
    @Environment(ExploreViewModel.self) private var exploreViewModel
    
    var body: some View {
        @Bindable var vm = viewModel
        
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        selectorRow
                        
                        
                        if viewModel.isReadyToCompare {
                            comparisonTable
                            resetButton
                        } else {
                            emptyPrompt
                        }
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Compare")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if viewModel.isReadyToCompare {
                    ToolbarItem(placement: .topBarTrailing) {
                        swapButton
                    }
                }
            }
            
            
            .sheet(isPresented: $vm.isSelectingFirst) {
                CountryPickerSheet(title: "Select First Country") { country in
                    viewModel.select(country: country, asFirst: true)
                }
            }
            
            .sheet(isPresented: $vm.isSelectingSecond) {
                CountryPickerSheet(title: "Select Second Country") { country in
                    viewModel.select(country: country, asFirst: false)
                }
            }
        }
    }
    
    
    private var selectorRow: some View {
        HStack(spacing: 12) {
            countrySelectorCard(
                country: viewModel.firstCountry,
                label: "First Country",
                color: .indigo
            ) {
                viewModel.isSelectingFirst = true
            }
            
            
            ZStack {
                Circle()
                    .fill(.indigo.opacity(0.12))
                    .frame(width: 36, height: 36)
                Text("VS")
                    .font(.system(.caption, design: .rounded, weight: .black))
                    .foregroundStyle(.indigo)
            }
            
            countrySelectorCard(
                country: viewModel.secondCountry,
                label: "Second Country",
                color: .purple
            ) {
                viewModel.isSelectingSecond = true
            }
        }
        .padding(.horizontal, 16)
    }
    
    
    private func countrySelectorCard(
        country: Country?,
        label: String,
        color: Color,
        onTap: @escaping () -> Void
    ) -> some View {
        Button(action: onTap) {
            VStack(spacing: 10) {
                if let country = country {
                    
                    AsyncImage(url: URL(string: country.flags.png)) { phase in
                        if case .success(let image) = phase {
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } else {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(.systemFill))
                        }
                    }
                    .frame(height: 54)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(color.opacity(0.3), lineWidth: 1)
                    )
                    
                    Text(country.name.common)
                        .font(.system(.footnote, design: .rounded, weight: .bold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.8)
                    
                } else {
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color.opacity(0.08))
                        .frame(height: 54)
                        .overlay(
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 24))
                                .foregroundStyle(color.opacity(0.5))
                        )
                    
                    Text(label)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.background)
                    .shadow(color: .black.opacity(0.07), radius: 8, x: 0, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        country != nil ? color.opacity(0.3) : Color.clear,
                        lineWidth: 1.5
                    )
            )
        }
        .buttonStyle(.plain)
    }
    
    
    private var comparisonTable: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Side by Side")
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 20)
                .padding(.bottom, 10)
            
            VStack(spacing: 0) {
                ForEach(Array(viewModel.comparisonRows.enumerated()), id: \.element.id) { index, row in
                    comparisonRow(row)
                    
                    if index < viewModel.comparisonRows.count - 1 {
                        Divider()
                            .padding(.leading, 18)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.background)
                    .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
            )
            .padding(.horizontal, 16)
        }
    }
    
    
    private func comparisonRow(_ row: ComparisonRow) -> some View {
        VStack(spacing: 8) {
            
            Text(row.label)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 12)
            
            HStack(alignment: .top, spacing: 0) {
                
                HStack(spacing: 4) {
                    if row.winner == .first {
                        Image(systemName: "arrowtriangle.up.fill")
                            .font(.caption2)
                            .foregroundStyle(.green)
                    }
                    Text(row.firstValue)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(row.winner == .first ? .indigo : .primary)
                        .multilineTextAlignment(.trailing)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.trailing, 16)
                
                Rectangle()
                    .fill(Color.secondary.opacity(0.2))
                    .frame(width: 1, height: 40)
                
                HStack(spacing: 4) {
                    Text(row.secondValue)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(row.winner == .second ? .purple : .primary)
                        .multilineTextAlignment(.leading)
                    if row.winner == .second {
                        Image(systemName: "arrowtriangle.up.fill")
                            .font(.caption2)
                            .foregroundStyle(.green)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 16)
            }
            .padding(.bottom, 12)
        }
    }
    
    private var swapButton: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                viewModel.swap()
            }
        } label: {
            Image(systemName: "arrow.left.arrow.right.circle.fill")
                .foregroundStyle(.indigo)
                .font(.system(size: 20))
        }
    }
    
    private var resetButton: some View {
        Button(role: .destructive) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                viewModel.reset()
            }
        } label: {
            Label("Clear Comparison", systemImage: "trash")
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .padding(.top, 4)
    }
    
    private var emptyPrompt: some View {
        VStack(spacing: 16) {
            Image(systemName: "arrow.left.arrow.right.circle")
                .font(.system(size: 56))
                .foregroundStyle(.indigo.opacity(0.4))
            
            Text("Compare Two Countries")
                .font(.title3)
                .fontWeight(.semibold)
            
            Text("Tap the cards above to choose countries,\nor use the compare button on any country's detail page.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.top, 40)
    }
}

struct CountryPickerSheet: View {
    
    let title: String
    let onSelect: (Country) -> Void
    
    @Environment(ExploreViewModel.self) private var exploreViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    
    private var filteredCountries: [Country] {
        if searchText.isEmpty {
            return exploreViewModel.countries
        }
        return exploreViewModel.countries.filter {
            $0.name.common.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationStack {
            List(filteredCountries) { country in
                Button {
                    onSelect(country)
                    dismiss()
                } label: {
                    HStack(spacing: 12) {
                        AsyncImage(url: URL(string: country.flags.png)) { phase in
                            if case .success(let image) = phase {
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } else {
                                Color(.systemFill)
                            }
                        }
                        .frame(width: 40, height: 27)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(country.name.common)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(.primary)
                            Text(country.region)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search countries...")
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
