import SwiftUI

struct ManagerView: View {
    @Binding var isPresented: Bool
    @State private var storedQuotes: [QuoteItem] = []

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text("Your Quote Library")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                Button("Done") { isPresented = false }
                    .buttonStyle(.borderedProminent)
            }
            .padding()

            List {
                ForEach(storedQuotes) { quote in
                    Text(quote.text)
                        .padding(.vertical, 4)
                }
                .onDelete(perform: deleteQuote) // Enablng deletion
            }
            .listStyle(.inset(alternatesRowBackgrounds: true))
            
            Text("Tip: Swipe left on a quote to delete it")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.bottom)
        }
        .frame(width: 500, height: 600)
        .onAppear(perform: loadQuotes)
    }

    func loadQuotes() {
        if let data = UserDefaults.standard.data(forKey: "saved_quotes_json"),
           let decoded = try? JSONDecoder().decode([QuoteItem].self, from: data) {
            storedQuotes = decoded
        }
    }

    func deleteQuote(at offsets: IndexSet) {
        storedQuotes.remove(atOffsets: offsets)
        // Save the updated list back to UserDefaults
        if let encoded = try? JSONEncoder().encode(storedQuotes) {
            UserDefaults.standard.set(encoded, forKey: "saved_quotes_json")
        }
    }
}
