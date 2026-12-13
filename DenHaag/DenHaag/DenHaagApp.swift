import SwiftUI
import FirebaseCore
import Testopname

@main
struct DenHaagApp: App {
    @StateObject private var languageManager = LanguageManager()
    // Eén gedeelde instantie voor onboarding én home, zodat de gekozen tegels
    // direct doorwerken (niet alleen via een UserDefaults-omweg).
    @StateObject private var settings = HomeSettingsModel()
    @StateObject private var versie = VersieManager()
    @StateObject private var afspraak = AfspraakStore()
    @StateObject private var berichten = BerichtenStore()
    @StateObject private var rol = RolManager()
    @StateObject private var melding = MeldingStore()
    /// Opname van een gebruikerstest (scherm, stem, gezicht); start in het profielmenu.
    @StateObject private var testopname = Testopname(instellingen: TestopnameInstellingen(
        studie: "Den Haag-app",
        organisatie: "de gemeente Den Haag",
        tint: AppColors.groen3,
        // Voorbeeldopdrachten: vervang ze per testronde door de echte.
        taken: [
            Testtaak(id: "lantaarnpaal", titel: "Lantaarnpaal melden",
                     opdracht: "De lantaarnpaal voor je huis is kapot. Geef dat door aan de gemeente."),
            Testtaak(id: "oud-papier", titel: "Oud papier opzoeken",
                     opdracht: "Je wilt weten wanneer het oud papier wordt opgehaald. Zoek dat op."),
            Testtaak(id: "afspraak", titel: "Afspraak bekijken",
                     opdracht: "Je hebt een afspraak bij de gemeente. Zoek op wanneer die is."),
        ],
        uiterlijk: .light
    ))
    @State private var showSplash = true
    @Environment(\.scenePhase) private var scenePhase

    init() {
        // Taal staat tijdelijk uit: altijd Nederlands, ook als er eerder iets anders is gekozen.
        UserDefaults.standard.set(AppLanguage.nl.rawValue, forKey: "app_language")
        FirebaseApp.configure()
        // Start de analytics-sessie zodra de app draait.
        AnalyticsService.shared.start()
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                // De app opent direct op home. De onboarding start je zelf
                // vanuit het profielmenu (SettingsView).
                MainTabView(settings: settings)
                .environmentObject(languageManager)
                .environmentObject(versie)
                .environmentObject(afspraak)
                .environmentObject(berichten)
                .environmentObject(rol)
                .environmentObject(melding)
                .environmentObject(testopname)
                .opacity(showSplash ? 0 : 1)

                if showSplash {
                    SplashView()
                        .transition(.opacity)
                }
            }
            .preferredColorScheme(.light)
            .animation(.easeInOut(duration: 0.6), value: showSplash)
            .onChange(of: scenePhase) { _, phase in
                // Bij naar de achtergrond gaan: eindsamenvatting wegschrijven.
                if phase == .background { AnalyticsService.shared.endSession() }
            }
            .onAppear {
                #if DEBUG
                FontDebug.printAllFonts()
                #endif
                // Splash screen: logo, daarna naar home
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    showSplash = false
                    #if DEBUG
                    // Testharnas: `-testopname` opent direct het akkoordscherm.
                    if ProcessInfo.processInfo.arguments.contains("-testopname") {
                        testopname.vraagAkkoord(deelnemer: "D00")
                    }
                    #endif
                }
            }
        }
    }
}
