import SwiftUI

struct ContentView: View {
    @FocusState private var isInputActive: Bool
    @StateObject private var photoFetcher = PhotoFetcher()
    
    // UI & Sidebar State
    @State private var showSidebar: Bool = false
    @State private var showManager: Bool = false
    
    // Content State
    @State private var gratitude: String = ""
    @State private var quickQuote: String = ""
    @State private var newTodoTitle: String = ""
    @State private var todos: [TodoItem] = []
    @State private var history: [DailyEntry] = []
    @State private var randomQuote: String = "Loading..."

    var body: some View {
        ZStack {
            if let img = photoFetcher.backgroundImage {
                img.resizable().aspectRatio(contentMode: .fill).ignoresSafeArea()

                HStack(spacing: 0) {
                    // 1. SIDEBAR (Gemini Style)
                    if showSidebar {
                        sidebarView
                            .transition(.move(edge: .leading))
                    }

                    // 2. MAIN CONTENT AREA
                    VStack(spacing: 20) {
                        topBar
                        
                        mainRitualCard
                            .padding(.horizontal, 20)
                        
                        bottomButtons
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture { isInputActive = false }
                }
                .foregroundColor(.white)
            }
        }
        .frame(width: 1000, height: 700)
        .animation(.spring(), value: showSidebar)
        .onAppear(perform: loadData)
        .task { await photoFetcher.fetchRandomPhoto() }
        .sheet(isPresented: $showManager) { ManagerView(isPresented: $showManager) }
    }

    // MARK: - UI Sub-Components
    
    var sidebarView: some View {
        VStack(alignment: .leading) {
            Text("HISTORY")
                .font(.system(size: 12, weight: .bold))
                .opacity(0.5)
                .padding(.top, 40)
                .padding(.leading)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(history) { entry in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.dateString)
                                .font(.system(size: 14, weight: .semibold))
                            Text("\(entry.completedTasks.count) tasks completed")
                                .font(.system(size: 11))
                                .opacity(0.6)
                        }
                        .padding(.leading)
                    }
                }
                .padding(.top, 20)
            }
        }
        .frame(width: 220)
        .background(.ultraThinMaterial.opacity(0.3))
    }

    var topBar: some View {
        HStack {
            Button(action: { showSidebar.toggle() }) {
                Image(systemName: "text.justify")
                    .font(.title3)
            }
            .buttonStyle(.plain)
            .opacity(0.7)
            
            Spacer()
            
            VStack(spacing: 4) {
                Text(randomQuote)
                    .font(.system(size: 40, weight: .light, design: .serif))
                    .italic()
                    .multilineTextAlignment(.center)
                
                Button { showManager = true } label: {
                    Image(systemName: "gearshape").font(.caption).opacity(0.4)
                }.buttonStyle(.plain)
            }
            
            Spacer()
            
            // Dummy spacer to balance the sidebar button
            Color.clear.frame(width: 30, height: 30)
        }
        .padding(.horizontal, 40)
        .padding(.top, 30)
    }

    var mainRitualCard: some View {
        VStack(spacing: 20) {
            HStack(alignment: .top, spacing: 40) {
                // Reflection Column
                VStack(alignment: .leading, spacing: 8) {
                    label(title: "DAILY REFLECTION", icon: "pencil")
                    TextEditor(text: $gratitude)
                        .padding(8)
                        .frame(height: 150)
                        .scrollContentBackground(.hidden)
                        .background(Color.black.opacity(0.15))
                        .cornerRadius(8)
                        .tint(.white.opacity(0.8))
                        .focused($isInputActive)
                }
                .frame(maxWidth: .infinity)
                
                // Tasks Column
                VStack(alignment: .leading, spacing: 8) {
                    label(title: "TODAY'S TASKS", icon: "checklist")
                    todoListView
                    
                    TextField("New task...", text: $newTodoTitle)
                        .textFieldStyle(.plain)
                        .padding(.leading, 8)
                        .tint(.white.opacity(0.8))
                        .focused($isInputActive)
                        .onSubmit(addTodo)
                }
                .frame(maxWidth: .infinity)
            }
            
            Divider().background(Color.white.opacity(0.1))

            // Quick Add Quote
            VStack(alignment: .leading, spacing: 8) {
                label(title: "QUICK ADD TO LIBRARY", icon: "quote.opening")
                HStack {
                    TextField("Type a quote to save...", text: $quickQuote)
                        .textFieldStyle(.plain)
                        .padding(.leading, 8)
                        .tint(.white.opacity(0.8))
                        .focused($isInputActive)
                        .onSubmit(saveQuickQuote)
                    
                    Button(action: saveQuickQuote) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.white.opacity(0.5))
                            .padding(.trailing, 8)
                    }
                    .buttonStyle(.plain)
                }
                .frame(height: 40)
                .background(Color.black.opacity(0.15))
                .cornerRadius(8)
            }
        }
        .padding(30)
        .background(.ultraThinMaterial.opacity(0.45))
        .cornerRadius(20)
    }

    var todoListView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                ForEach($todos) { $todo in
                    HStack {
                        Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                            .onTapGesture {
                                todo.isCompleted.toggle()
                                saveTodos()
                                isInputActive = false
                            }
                        Text(todo.title)
                            .strikethrough(todo.isCompleted)
                            .opacity(todo.isCompleted ? 0.4 : 0.9)
                        Spacer()
                    }
                }
            }
        }
        .frame(height: 120)
    }

    var bottomButtons: some View {
        Button(action: archiveAndStartDay) {
            Text("Start my day")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 40)
                .padding(.vertical, 12)
                .background(Capsule().fill(Color.white.opacity(0.15)))
        }
        .buttonStyle(.plain)
        .padding(.bottom, 30)
    }

    func label(title: String, icon: String) -> some View {
        HStack {
            Image(systemName: icon)
            Text(title)
        }
        .font(.system(size: 9, weight: .bold)).opacity(0.4)
    }

    // MARK: - Logic
    
    func archiveAndStartDay() {
        let entry = DailyEntry(
            date: Date(),
            gratitude: gratitude,
            completedTasks: todos.filter { $0.isCompleted }.map { $0.title },
            pendingTasks: todos.filter { !$0.isCompleted }.map { $0.title }
        )
        history.insert(entry, at: 0)
        if let encoded = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encoded, forKey: "ritual_history")
        }
        NSApplication.shared.terminate(nil)
    }

    func addTodo() {
        if !newTodoTitle.isEmpty {
            todos.append(TodoItem(title: newTodoTitle))
            newTodoTitle = ""
            saveTodos()
        }
    }

    func saveQuickQuote() {
        var library: [QuoteItem] = []
        if let data = UserDefaults.standard.data(forKey: "saved_quotes_json"),
           let decoded = try? JSONDecoder().decode([QuoteItem].self, from: data) {
            library = decoded
        }
        library.append(QuoteItem(text: quickQuote))
        if let encoded = try? JSONEncoder().encode(library) {
            UserDefaults.standard.set(encoded, forKey: "saved_quotes_json")
        }
        quickQuote = ""
    }

    func saveTodos() {
        if let encoded = try? JSONEncoder().encode(todos) {
            UserDefaults.standard.set(encoded, forKey: "user_todos")
        }
    }

    func loadData() {
        // Load Todos
        if let data = UserDefaults.standard.data(forKey: "user_todos"),
           let decoded = try? JSONDecoder().decode([TodoItem].self, from: data) {
            todos = decoded
        }
        // Load History
        if let data = UserDefaults.standard.data(forKey: "ritual_history"),
           let decoded = try? JSONDecoder().decode([DailyEntry].self, from: data) {
            history = decoded
        }
        // Load Quote
        if let data = UserDefaults.standard.data(forKey: "saved_quotes_json"),
           let decoded = try? JSONDecoder().decode([QuoteItem].self, from: data) {
            randomQuote = decoded.randomElement()?.text ?? "Your library is ready for quotes."
        }
    }
}

// MARK: - Final Data Models
struct DailyEntry: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var gratitude: String
    var completedTasks: [String]
    var pendingTasks: [String]
    
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM ''yy"
        return formatter.string(from: date)
    }
}
struct TodoItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isCompleted: Bool = false
}

struct QuoteItem: Identifiable, Codable {
    var id = UUID()
    var text: String
}

