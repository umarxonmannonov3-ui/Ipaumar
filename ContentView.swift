import SwiftUI
import NetworkExtension

struct DNSServer: Identifiable, Hashable {
    let id: String
    let name: String
    let subtitle: String
    let addresses: [String]
    let dohURL: URL

    static let all: [DNSServer] = [
        DNSServer(
            id: "cloudflare",
            name: "AIM LOCK💯",
            subtitle: "Tezkor va aniq nishon DNS",
            addresses: ["1.1.1.1", "1.0.0.1"],
            dohURL: URL(string: "https://cloudflare-dns.com")!
        ),
        DNSServer(
            id: "google",
            name: "165FPS MAX😈",
            subtitle: "Maksimal tezlik va barqaror ping",
            addresses: ["8.8.8.8", "8.8.4.4"],
            dohURL: URL(string: "https://dns.google")!
        ),
        DNSServer(
            id: "quad9",
            name: "LESS RECOL💀",
            subtitle: "Barqaror va himoyalangan ulanish",
            addresses: ["9.9.9.9", "149.112.112.112"],
            dohURL: URL(string: "https://quad9.net")!
        )
    ]
}

final class DNSController: ObservableObject {
    @Published var selectedServer = DNSServer.all[0]
    @Published var isConfigured = false
    @Published var isWorking = false
    @Published var status = "Ulanmagan"
    @Published var alertTitle = ""
    @Published var alertMessage = ""
    @Published var showingAlert = false

    private let manager = NEDNSSettingsManager.shared()

    func refreshStatus() {
        isWorking = true
        manager.loadFromPreferences { [weak self] error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isWorking = false
                if let error = error {
                    self.showError("DNS sozlamalarini o‘qib bo‘lmadi", error: error)
                    return
                }
                self.isConfigured = self.manager.dnsSettings != nil
                if self.manager.isEnabled {
                    self.status = "DNS yoqilgan va faol"
                } else if self.isConfigured {
                    self.status = "Saqlandi — Settings orqali yoqing"
                } else {
                    self.status = "Ulanmagan"
                }
            }
        }
    }

    func connect() {
        guard !isWorking else { return }
        isWorking = true
        status = "Shifrlangan DNS tayyorlanmoqda…"

        manager.loadFromPreferences { [weak self] error in
            guard let self = self else { return }
            if let error = error {
                self.finishWithError("DNS sozlamalarini yuklab bo‘lmadi", error: error)
                return
            }

            let settings = NEDNSOverHTTPSSettings(servers: self.selectedServer.addresses)
            settings.serverURL = self.selectedServer.dohURL
            settings.matchDomains = [""]
            self.manager.localizedDescription = "UMAR VIP DNS"
            self.manager.dnsSettings = settings

            self.manager.saveToPreferences { saveError in
                DispatchQueue.main.async {
                    self.isWorking = false
                    if let saveError = saveError {
                        self.showError("DNS o‘rnatishda xatolik", error: saveError)
                        return
                    }
                    self.isConfigured = true
                    self.status = "Saqlandi — Settings > General > VPN & Device Management > DNS bo‘limidan UMAR VIP DNS ni yoqing."
                    self.alertTitle = "Yana bir qadam"
                    self.alertMessage = "DNS ishlashi uchun Settings → General → VPN & Device Management → DNS bo‘limiga kiring va UMAR VIP DNS ni tanlang."
                    self.showingAlert = true
                }
            }
        }
    }

    func disconnect() {
        guard !isWorking else { return }
        isWorking = true
        manager.loadFromPreferences { [weak self] error in
            guard let self = self else { return }
            if let error = error {
                self.finishWithError("DNS sozlamalarini yuklab bo‘lmadi", error: error)
                return
            }
            self.manager.removeFromPreferences { removeError in
                DispatchQueue.main.async {
                    self.isWorking = false
                    if let removeError = removeError {
                        self.showError("DNS ni o‘chirib bo‘lmadi", error: removeError)
                        return
                    }
                    self.isConfigured = false
                    self.status = "DNS konfiguratsiyasi o‘chirildi"
                }
            }
        }
    }

    private func finishWithError(_ title: String, error: Error) {
        DispatchQueue.main.async {
            self.isWorking = false
            self.showError(title, error: error)
        }
    }

    private func showError(_ title: String, error: Error) {
        alertTitle = title
        alertMessage = "\(error.localizedDescription)\n\nAgar ruxsat (entitlement) xatosi chiqsa, provisioning profile ichida Network Extension → DNS Settings yoqilgan bo‘lishi kerak."
        showingAlert = true
        status = "O‘rnatishda xatolik"
    }
}
struct ContentView: View {
    @StateObject private var dns = DNSController()
    @Environment(\.openURL) private var openURL

    private var logoImage: UIImage? {
        if let path = Bundle.main.path(forResource: "logo", ofType: "jpg") {
            return UIImage(contentsOfFile: path)
        }
        if let path = Bundle.main.path(forResource: "logo", ofType: "png") {
            return UIImage(contentsOfFile: path)
        }
        return nil
    }

    var body: some View {
        ZStack {
            // 1. ANIQ KO'RINADIGAN MOVIY-QORA VA BO'RI RASMLI ORQA FON
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.18, blue: 0.28),
                    Color(red: 0.02, green: 0.09, blue: 0.16),
                    Color(red: 0.01, green: 0.04, blue: 0.08)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            if let uiImage = logoImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 420)
                    .opacity(0.16)
                    .blur(radius: 1.5)
            }

            RadialGradient(
                colors: [Color.cyan.opacity(0.28), Color.clear],
                center: .top,
                startRadius: 20,
                endRadius: 360
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 18) {
                    // YUQORI O'NG BURCHAKDAGI TELEGRAM TUGMASI
                    HStack {
                        Spacer()
                        Button {
                            if let url = URL(string: "https://t.me/UMARxxeorg") {
                            
                                openURL(url)
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "paperplane.fill")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(6)
                                    .background(Color(red: 0.16, green: 0.67, blue: 0.93))
                                    .clipShape(Circle())

                                Text("@UMARxxe")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(.white)
                            }
                            .padding(.vertical, 5)
                            .padding(.leading, 6)
                            .padding(.trailing, 12)
                            .background(Color.black.opacity(0.45))
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(Color.cyan.opacity(0.6), lineWidth: 1)
                            )
                        }
                    }
                    .padding(.top, 4)

                    // 2. TEPADAGI BO'RI LOGOTIPI VA ILOVA NOMI
                    VStack(spacing: 10) {
                        Group {
                            if let uiImage = logoImage {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFit()
                            } else {
                                Image(systemName: "shield.checkered")
                                    .resizable()
                                    .scaledToFit()
                                    .padding(35)
                                    .foregroundColor(.cyan)
                            }
                        }
                        .frame(width: 175, height: 175)
                        .background(Color.black.opacity(0.5))
                        .clipShape(RoundedRectangle(cornerRadius: 26))
                        .overlay(
                            RoundedRectangle(cornerRadius: 26)
                                .stroke(Color.cyan, lineWidth: 2.5)
                        )
                        .shadow(color: .cyan.opacity(0.6), radius: 18)

                        Text("UMAR VIP DNS")
                            .font(.title2.weight(.black))
                            .foregroundColor(.cyan)
                            .tracking(3)

                        Text("Tezkor • Xavfsiz • Barqaror")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.85))
                    }

                    // REJIM TANLASH QISMI
                    VStack(alignment: .leading, spacing: 12) {
                        Text("REJIMNI TANLANG")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.cyan)

                        ForEach(DNSServer.all) { server in
                            Button {
                                dns.selectedServer = server
                            } label: {
                                HStack(spacing: 12) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(server.name)
                                            .font(.headline.weight(.bold))
                                            .foregroundColor(.white)
                                        Text(server.subtitle)
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.7))
                                    }
                                    Spacer()
                                    if dns.selectedServer == server {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.title3)
                                            .foregroundColor(.cyan)
                                    }
                                }
                                .padding(14)
                                .background(
                                    dns.selectedServer == server
                                    ? Color.cyan.opacity(0.18)
                                    : Color.black.opacity(0.35)
                                )
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(dns.selectedServer == server ? Color.cyan : Color.white.opacity(0.15), lineWidth: 1.2)
                                )
                            }
                            .buttonStyle(.plain)
                            .disabled(dns.isWorking || dns.isConfigured)
                        }
                    }
                    .padding(16)
                    .background(Color.black.opacity(0.35))
                    .cornerRadius(18)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.cyan.opacity(0.25), lineWidth: 1)
                    )

                    // HOLAT (STATUS) QISMI
                    VStack(spacing: 8) {
                        Image(systemName: dns.isConfigured ? "checkmark.shield.fill" : "shield.lefthalf.filled")
                            .font(.system(size: 32))
                            .foregroundColor(dns.isConfigured ? .green : .orange)
                        Text(dns.status)
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 10)

                    // ULANISH TUGMASI
                    Button {
                        if dns.isConfigured {
                            dns.disconnect()
                        } else {
                            dns.connect()
                        }
                    } label: {
                        HStack {
                            if dns.isWorking {
                                ProgressView().tint(.black)
                            }
                            Text(dns.isConfigured ? "DNS NI O‘CHIRISH" : "ULANISH (CONNECT)")
                                .fontWeight(.black)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(dns.isConfigured ? Color.orange : Color.cyan)
                        .foregroundColor(.black)
                        .cornerRadius(14)
                        .shadow(color: (dns.isConfigured ? Color.orange : Color.cyan).opacity(0.5), radius: 12)
                    }
                    .disabled(dns.isWorking)

                    Button("HOLATNI YANGILASH") {
                        dns.refreshStatus()
                    }
                    .font(.caption.weight(.bold))
                    .foregroundColor(.cyan)
                    .disabled(dns.isWorking)

                    Text("Encrypted DNS over HTTPS • Tizim bo‘ylab himoya")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.55))
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 10)
                }
                .padding()
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { dns.refreshStatus() }
        .alert(dns.alertTitle, isPresented: $dns.showingAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(dns.alertMessage)
        }
    }
}
