import SwiftUI

struct ManagerView: View {
    @Binding var isPresented: Bool
    @State private var storedQuotes: [QuoteItem] = []
    @State private var selection: QuoteItem.ID?

    var body: some View {
        VStack(spacing: 16) {
            header

            List(selection: $selection) {
                ForEach(storedQuotes) { quote in
                    Text(quote.text)
                        .padding(.vertical, 4)
                        .contextMenu {
                            Button(role: .destructive) {
                                deleteSelected()
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
                .onDelete(perform: deleteQuote)
            }
            .listStyle(.inset)
            .onDeleteCommand(perform: deleteSelected)

            footer
        }
        .frame(width: 500, height: 600)
        .onAppear(perform: loadQuotes)
        .toolbar {
            ToolbarItem {
                Button(role: .destructive) {
                    deleteSelected()
                } label: {
                    Image(systemName: "trash")
                }
                .disabled(selection == nil)
            }
        }
    }

    // MARK: - UI Sections

    var header: some View {
        HStack {
            Text("Your Quote Library")
                .font(.title2)
                .fontWeight(.bold)

            Spacer()

            Button("Done") {
                isPresented = false
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.horizontal)
        .padding(.top)
    }

    var footer: some View {
        Text("Select a quote and press Delete, right-click, or use the trash icon.")
            .font(.caption)
            .foregroundColor(.secondary)
            .padding(.bottom)
    }

    // MARK: - Data

    func loadQuotes() {
        if let data = UserDefaults.standard.data(forKey: "saved_quotes_json"),
           let decoded = try? JSONDecoder().decode([QuoteItem].self, from: data) {
            storedQuotes = decoded
        }
    }

    func deleteQuote(at offsets: IndexSet) {
        storedQuotes.remove(atOffsets: offsets)
        save()
    }

    func deleteSelected() {
        guard let selection else { return }
        storedQuotes.removeAll { $0.id == selection }
        self.selection = nil
        save()
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(storedQuotes) {
            UserDefaults.standard.set(encoded, forKey: "saved_quotes_json")
        }
    }
}

