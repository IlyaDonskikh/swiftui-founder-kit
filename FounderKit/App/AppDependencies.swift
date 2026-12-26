import Foundation

/// The one place that knows both the local and the server implementations.
enum AppDependencies {
    static func notesRepository(bundle: Bundle = .main) -> (any NotesRepository)? {
        switch bundle.object(forInfoDictionaryKey: "AppEnvironment") as? String {
        case "mock":
            #if DEBUG
            let arguments = ProcessInfo.processInfo.arguments
            if arguments.contains("-ui-testing") {
                let seed = arguments.contains("-empty-notebook") ? [] : SampleNotes.make()
                return LocalNotesRepository(fileURL: nil, seed: seed)
            }
            #endif
            let file = URL.applicationSupportDirectory.appending(path: "notes.json")
            return LocalNotesRepository(fileURL: file, seed: SampleNotes.make())
        case "dev", "prod":
            guard let value = bundle.object(forInfoDictionaryKey: "APIBaseURL") as? String,
                  let url = apiURL(value) else { return nil }
            return APINotesRepository(baseURL: url)
        default:
            return nil
        }
    }

    static func apiURL(_ value: String) -> URL? {
        guard let url = URL(string: value, encodingInvalidCharacters: false),
              url.scheme?.lowercased() == "https", let host = url.host(), !host.isEmpty,
              url.user() == nil, url.password() == nil,
              url.query() == nil, url.fragment == nil else { return nil }
        return url
    }
}
