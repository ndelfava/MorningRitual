import SwiftUI

struct ContentView: View {
    @AppStorage("last_active_date") private var lastActiveDate: Double = Date().timeIntervalSince1970
    

    @FocusState private var isInputActive: Bool
    @StateObject private var photoFetcher = PhotoFetcher()
    
    // UI State
    @State private var showSidebar = false
    @State private var showManager = false
    @State private var reflectionSubmitted = false

    
    // Content State
    @State private var selectedEntry: DailyEntry?
    @State private var showEntryDetail = false
    @State private var gratitude = ""
    @State private var quickQuote = ""
    @State private var newTodoTitle = ""
    @State private var todos: [TodoItem] = []
    @State private var history: [DailyEntry] = []
    @State private var randomQuote = "Loading..."

    var body: some View {
        ZStack {
            // MARK: - Window-Filling Background (CRITICAL FIX)
            if let img = photoFetcher.backgroundImage {
                img.resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            } else {
                Color.black.ignoresSafeArea()
            }

            // MARK: - App UI (Fixed-Size Canvas)
            ZStack(alignment: .topLeading) {
                HStack(spacing: 0) {
                    if showSidebar {
                        sidebarView
                            .transition(.move(edge: .leading))
                            .zIndex(1)
                    }

                    VStack(spacing: 0) {
                        header
                        mainRitualCard
                            .padding(.horizontal, 40)

                        Spacer()

                        bottomButtons
                            .padding(.bottom, 40)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture { isInputActive = false }
                }

                sidebarToggleButton
            }
            .frame(width: 1000, height: 750)
        }
        .onAppear {
            handleDayRolloverIfNeeded()
            loadData()
        }

        .task { await photoFetcher.fetchRandomPhoto() }
        .sheet(isPresented: $showManager) {
            ManagerView(isPresented: $showManager)
        }
        .sheet(item: $selectedEntry) { entry in
            EntryDetailView(entry: entry)
        }
    }

    // MARK: - Header

    var header: some View {
        VStack(spacing: 10) {
            Text(randomQuote)
                .font(.system(size: 40, weight: .light, design: .serif))
                .italic()
                .multilineTextAlignment(.center)
                .padding(.horizontal, 100)

            Button { showManager = true } label: {
                Image(systemName: "gearshape")
                    .font(.caption)
                    .opacity(0.4)
            }
            .buttonStyle(.plain)
        }
        .frame(height: 250)
        .padding(.top, 40)
    }

    // MARK: - Sidebar Toggle

    var sidebarToggleButton: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                showSidebar.toggle()
            }
        } label: {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 22, weight: .light))
                .padding(.top, 25)
                .padding(.leading, 25)
        }
        .buttonStyle(.plain)
        .zIndex(2)
    }

    // MARK: - Sidebar

    var sidebarView: some View {
        VStack(alignment: .leading) {
            Text("HISTORY")
                .font(.system(size: 10, weight: .black))
                .opacity(0.4)
                .padding(.top, 75)
                .padding(.leading)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(history) { entry in
                        Button {
                            selectedEntry = entry
                            showEntryDetail = true
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(entry.dateString)
                                    .font(.system(size: 13, weight: .semibold))

                                Text("\(entry.completedTasks.count) / \(entry.completedTasks.count + entry.pendingTasks.count) tasks completed")
                                    .font(.system(size: 11))
                                    .opacity(0.6)
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(.ultraThinMaterial.opacity(0.4))
                            .cornerRadius(10)
                        }
                        .buttonStyle(.plain)
                    }

                }
                .padding(.top, 20)
            }
        }
        .frame(width: 220)
        .background(.ultraThinMaterial.opacity(0.3))
    }

    // MARK: - Main Card

    var mainRitualCard: some View {
        VStack(spacing: 20) {
            HStack(alignment: .top, spacing: 40) {
                reflectionSection
                todoSection
            }

            Divider().background(Color.white.opacity(0.1))

            quickQuoteSection
        }
        .padding(30)
        .background(.ultraThinMaterial.opacity(0.5))
        .cornerRadius(24)
    }

    var reflectionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            label(title: "DAILY REFLECTION", icon: "pencil")
            TextEditor(text: $gratitude)
                .padding(12)
                .frame(height: 140)
                .scrollContentBackground(.hidden)
                .background(Color.black.opacity(0.2))
                .cornerRadius(10)
                .tint(.white)
                .focused($isInputActive)
            Button {
                submitReflection()
            } label: {
                Text(reflectionSubmitted ? "Reflection Submitted" : "Submit Reflection")
                    .font(.caption)
                    .foregroundColor(reflectionSubmitted ? .green : .white)
            }
            .buttonStyle(.bordered)
            .disabled(reflectionSubmitted)

        }
        .frame(maxWidth: .infinity)
    }

    var todoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            label(title: "TODAY'S TASKS", icon: "checklist")
            todoListView
            TextField("New task...", text: $newTodoTitle)
                .textFieldStyle(.plain)
                .padding(.leading, 12)
                .tint(.white)
                .focused($isInputActive)
                .onSubmit(addTodo)
        }
        .frame(maxWidth: .infinity)
    }

    var quickQuoteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            label(title: "QUICK ADD TO LIBRARY", icon: "quote.opening")
            HStack {
                TextField("Type a quote...", text: $quickQuote)
                    .textFieldStyle(.plain)
                    .padding(.leading, 12)
                    .tint(.white)
                    .focused($isInputActive)
                    .onSubmit(saveQuickQuote)

                Button(action: saveQuickQuote) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.4))
                        .padding(.trailing, 8)
                }
                .buttonStyle(.plain)
            }
            .frame(height: 44)
            .background(Color.black.opacity(0.2))
            .cornerRadius(10)
        }
    }

    // MARK: - Todo List

    var todoListView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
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
        .frame(height: 110)
    }

    // MARK: - Bottom Button

    var bottomButtons: some View {
        Button(action: archiveAndStartDay) {
            Text("Start my day")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 200, height: 48)
                .background(Capsule().fill(Color.white.opacity(0.15)))
                .overlay(Capsule().stroke(Color.white.opacity(0.1)))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Helpers

    func label(title: String, icon: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
            Text(title)
        }
        .font(.system(size: 10, weight: .black))
        .opacity(0.3)
    }

    // MARK: - Logic

    func archiveAndStartDay() {
        let entry = DailyEntry(
            date: Date(),
            reflection: gratitude,
            completedTasks: todos.filter { $0.isCompleted }.map { $0.title },
            pendingTasks: todos.filter { !$0.isCompleted }.map { $0.title }
        )

        history.insert(entry, at: 0)

        if let encoded = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encoded, forKey: "ritual_history")
        }

        NSApplication.shared.terminate(nil)
    }
    
    func handleDayRolloverIfNeeded() {
        reflectionSubmitted = false

        let lastDate = Date(timeIntervalSince1970: lastActiveDate)

        guard isNewDay(lastDate: lastDate) else { return }

        archiveDayAutomatically()
        todos = []
        gratitude = ""

        saveTodos()
        lastActiveDate = Date().timeIntervalSince1970
    }
    
    func submitReflection() {
        reflectionSubmitted = true

        // Optional: save immediately
        UserDefaults.standard.set(gratitude, forKey: "today_reflection")
    }



    func addTodo() {
        guard !newTodoTitle.isEmpty else { return }
        todos.append(TodoItem(title: newTodoTitle))
        newTodoTitle = ""
        saveTodos()
    }

    func saveQuickQuote() {
        var lib: [QuoteItem] = []

        if let data = UserDefaults.standard.data(forKey: "saved_quotes_json"),
           let decoded = try? JSONDecoder().decode([QuoteItem].self, from: data) {
            lib = decoded
        }

        lib.append(QuoteItem(text: quickQuote))

        if let encoded = try? JSONEncoder().encode(lib) {
            UserDefaults.standard.set(encoded, forKey: "saved_quotes_json")
        }

        quickQuote = ""
    }

    func saveTodos() {
        if let encoded = try? JSONEncoder().encode(todos) {
            UserDefaults.standard.set(encoded, forKey: "user_todos")
        }
    }
    
    func isNewDay(lastDate: Date) -> Bool {
        !Calendar.current.isDateInToday(lastDate)
    }
    
    func archiveDayAutomatically() {
        let entry = DailyEntry(
            date: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(),
            reflection: gratitude,
            completedTasks: todos.filter { $0.isCompleted }.map { $0.title },
            pendingTasks: todos.filter { !$0.isCompleted }.map { $0.title }
        )

        history.insert(entry, at: 0)

        if let encoded = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encoded, forKey: "ritual_history")
        }
    }



    func loadData() {
        if let data = UserDefaults.standard.data(forKey: "user_todos"),
           let decoded = try? JSONDecoder().decode([TodoItem].self, from: data) {
            todos = decoded
        }

        if let data = UserDefaults.standard.data(forKey: "ritual_history"),
           let decoded = try? JSONDecoder().decode([DailyEntry].self, from: data) {
            history = decoded
        }

        if let data = UserDefaults.standard.data(forKey: "saved_quotes_json"),
           let decoded = try? JSONDecoder().decode([QuoteItem].self, from: data) {
            randomQuote = decoded.randomElement()?.text ?? "Your library is ready."
        }
    }
}
struct TodoItem: Identifiable, Codable { var id = UUID(); var title: String; var isCompleted: Bool = false }
struct QuoteItem: Identifiable, Codable { var id = UUID(); var text: String }
struct DailyEntry: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var reflection: String
    var completedTasks: [String]
    var pendingTasks: [String]

    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}
