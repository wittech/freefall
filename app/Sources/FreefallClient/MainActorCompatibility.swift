#if compiler(<5.9)
import Dispatch

extension MainActor {
    // Swift 5.8 has no assumeIsolated. These synchronous AppKit callbacks
    // are delivered on the main queue, as are the two CLI render entries.
    @MainActor(unsafe)
    public static func assumeIsolated<T>(_ body: @MainActor () throws -> T) rethrows -> T {
        dispatchPrecondition(condition: .onQueue(.main))
        return try body()
    }
}
#endif
