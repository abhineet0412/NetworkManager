enum TestURL {
    static let quotesURL = "https://stewartlynch.github.io/Samples/quotes.json"
    static let quotesURLRequestError = "https://invalid.stewartlynch.github.io/Samples/quotes.json"
    static let quotesURLResponseError = "data:text/plain,hello"
    static let quotesURLStatusError = "https://httpbin.org/status/500"
    static let quotesURLBadJSON = "https://stewartlynch.github.io/Samples/errorQuotes.json"
    
    static let jokesURL = "https://stewartlynch.github.io/Samples/jokes.json"
    
    static let quotes2URL = "https://stewartlynch.github.io/Samples/quotes2.json"
}

struct Quote: Decodable, Identifiable {
    let id: Int
    let text: String
    let author: String
    let entryDate: Date
}

import SwiftUI

struct QuotesView: View {
//    @State private var quotes: [Quote]? = nil
//    @State private var networkError: Error? = nil
//    let manager = NetworkManager.shared
    @State private var viewModel = DataViewModel<Quote>(urlString: TestURL.quotesURL)
    var body: some View {
        Group {
            
                if !viewModel.data.isEmpty {
                    List(viewModel.data.shuffled()) { quote in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(quote.text)
                                .font(.headline)
                            HStack {
                                Text(quote.author)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(quote.entryDate, format: .dateTime.month().day().year())
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .listStyle(.plain)
                    .refreshable {
                        Task {
                            await viewModel.fetchData()
                        }
                    }
                } else {
                    ContentUnavailableView("No Quotes available", systemImage: "quote.closing")
                }
            
        }
        .withLoader(isLoading: viewModel.isLoading, title: "Quotes")
        .task {
            await viewModel.fetchData()
            
        }
    }
}




#Preview {
    NavigationStack {
        QuotesView()
            .navigationTitle(ViewOption.first.title)
            .toolbarTitleDisplayMode(.inlineLarge)
    }
}
