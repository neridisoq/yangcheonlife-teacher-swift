import Foundation

@MainActor
class TeacherService: ObservableObject {
    static let shared = TeacherService()
    
    @Published var teachers: [Teacher] = []
    @Published var isLoading: Bool = false
    @Published var lastError: Error?
    
    private let baseURL = "https://comsiteacher.helgisnw.me"
    
    private init() {}
    
    func loadTeachers() async {
        isLoading = true
        lastError = nil
        
        do {
            guard let url = URL(string: "\(baseURL)/teachers") else {
                throw URLError(.badURL)
            }
            
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            
            let decodedTeachers = try JSONDecoder().decode([Teacher].self, from: data)
            teachers = decodedTeachers
            
        } catch {
            lastError = error
            print("Failed to load teachers: \(error)")
        }
        
        isLoading = false
    }
}
