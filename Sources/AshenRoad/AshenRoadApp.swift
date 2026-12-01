import SwiftUI

@main
struct AshenRoadApp: App {
    @AppStorage("largeText") private var largeText = false

    var body: some Scene {
        WindowGroup {
            if largeText {
                RootView().dynamicTypeSize(.accessibility3)
            } else {
                RootView()
            }
        }
    }
}
