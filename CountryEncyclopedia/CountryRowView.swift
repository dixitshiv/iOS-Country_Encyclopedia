import SwiftUI

struct CountryRowView: View {
    
    let country: Country
    let isFavorite: Bool
    let onFavoriteTap: () -> Void
    
    var body: some View {
        HStack(spacing: 14) {
            
            
            AsyncImage(url: URL(string: country.flags.png)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    Image(systemName: "flag.fill")
                        .foregroundStyle(.secondary)
                case .empty:
                    ProgressView()
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 56, height: 38)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.primary.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
            
            
            VStack(alignment: .leading, spacing: 3) {
                Text(country.name.common)
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                
                HStack(spacing: 6) {
                    
                    Text(country.region)
                        .font(.caption2)
                        .fontWeight(.medium)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(regionColor(for: country.region).opacity(0.15))
                        .foregroundStyle(regionColor(for: country.region))
                        .clipShape(Capsule())
                    
                    if let capital = country.capital?.first {
                        Text("· \(capital)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            
            Spacer()
            
            
            Button(action: onFavoriteTap) {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(isFavorite ? .red : .secondary)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.background)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
    }
    
    
    private func regionColor(for region: String) -> Color {
        switch region {
        case "Africa":   return .orange
        case "Americas": return .green
        case "Asia":     return .red
        case "Europe":   return .blue
        case "Oceania":  return .purple
        default:         return .gray
        }
    }
}
