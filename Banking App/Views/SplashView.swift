import SwiftUI
struct SplashView: View {
    var body: some View {
        ZStack {
            Color.blue
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Image(systemName: "building.columns.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.white)

                Text("My Banking")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)

                Text("Secure • Simple • Smart")
                    .foregroundColor(.white.opacity(0.8))
            }
        }
    }
}
