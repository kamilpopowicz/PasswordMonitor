<p align="center">
  <a href="README.md">English</a> · <strong>Polski</strong>
</p>

<p align="center">
  <img src="PasswordMonitor/Assets.xcassets/AppIcon.appiconset/icon_128@2x.png" width="96" height="96" alt="Ikona PasswordMonitor" />
</p>

<h1 align="center">PasswordMonitor</h1>

<p align="center">
  Natywna aplikacja paska menu macOS do monitorowania wygasania haseł Active Directory, zapobiegania blokadom w weekendy oraz zmiany hasła AD z automatyczną synchronizacją pęku kluczy logowania.
</p>

<p align="center">
  <a href="https://github.com/kamilpopowicz/PasswordMonitor/releases"><img src="https://img.shields.io/github/v/release/kamilpopowicz/PasswordMonitor?display_name=tag&sort=semver" alt="Najnowsze wydanie" /></a>
  <a href="https://github.com/kamilpopowicz/PasswordMonitor/actions/workflows/pr-tests.yml"><img src="https://github.com/kamilpopowicz/PasswordMonitor/actions/workflows/pr-tests.yml/badge.svg" alt="Status testów CI" /></a>
  <img src="https://img.shields.io/badge/macOS-14.0%2B-0071E3?logo=apple&logoColor=white" alt="Platforma: macOS 14.0+" />
  <img src="https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white" alt="Język: Swift 5" />
  <a href="LICENSE"><img src="https://img.shields.io/github/license/kamilpopowicz/PasswordMonitor" alt="Licencja: MIT" /></a>
  <a href="#instalacja"><img src="https://img.shields.io/badge/Instalacja-Szybki%20start-2EA043" alt="Zainstaluj PasswordMonitor" /></a>
</p>

---

<p align="center">
  <img src="docs/assets/pl/menubar-showcase.png" alt="Popover paska menu PasswordMonitor w trybie ciemnym (status OK) i jasnym (Weekend Guard)" width="760" />
  <br />
  <sub><em>Popover paska menu w trybie ciemnym (status OK) oraz w trybie jasnym z Weekend Guard wyróżniającym piątkowy termin na czerwono.</em></sub>
</p>

---

## Kluczowe funkcje

### Monitorowanie wygasania, alerty modalne i Weekend Guard

- Odliczanie na żywo prezentowane w dniach, a poniżej 24 godzin w godzinach i minutach, wraz z dokładną datą wygaśnięcia i nazwą dnia tygodnia.
- **Weekend Guard i kalendarz świąt**: Gdy wygaśnięcie hasła przypada między piątkiem 16:00 a poniedziałkiem 08:00, dzień tygodnia jest wyróżniony na czerwono. Próg ostrzeżenia automatycznie przesuwa się wcześniej z uwzględnieniem weekendów i wbudowanego kalendarza świąt państwowych offline (`PL`, `DE`, `US`, `UK`, `EU` wykrywany z ustawień macOS, plus opcjonalny bufor dni roboczych w Trybie zaawansowanym), chroniąc przed blokadą konta w długi weekend.
- Automatyczne rozpoznawanie węzła Active Directory wiąże domenę użytkownika i odczytuje atrybut `SMBPasswordLastSet` bezpośrednio przez OpenDirectory.
- Dedykowany modalny alert wygasania z zegarem `GG:MM:SS` na żywo, odłożeniem na 3 godziny (bezpiecznie nadpisywanym o zaplanowanej porze powiadomienia) oraz wbudowaną instrukcją synchronizacji pęku kluczy `logowanie`.

<p align="center">
  <img src="docs/assets/pl/alert-keychain-showcase.png" alt="Modalny alert wygasania hasła z odliczaniem na żywo i kartą synchronizacji pęku kluczy" width="800" />
  <br />
  <sub><em>Modalny alert wygasania z odliczaniem i wyróżnieniem Weekend Guard oraz wbudowana instrukcja synchronizacji pęku kluczy.</em></sub>
</p>

### Zmiana hasła Active Directory w aplikacji i synchronizacja pęku kluczy

- Zmiana hasła konta domenowego AD i mobilnego bezpośrednio w aplikacji, bez otwierania Ustawień systemowych czy portali webowych.
- Analizator siły nowego hasła na żywo wraz ze sprawdzaniem zgodności z polityką domenową (minimalna długość, klasy znaków, powtarzalność).
- Test połączenia przed otwarciem formularza weryfikuje dostępność kontrolera domeny (AD / VPN).
- Automatyczna synchronizacja pęku kluczy `logowanie` (`login.keychain-db`) zaraz po zmianie hasła w domenie, z bezpiecznym ponawianiem i stabilnymi kodami diagnostycznymi bez wycieków sekretów (`PM-PWD-*`, `PM-KCH-*`).

<p align="center">
  <img src="docs/assets/pl/password-change-showcase.png" alt="Okno zmiany hasła domenowego Active Directory ze wskaźnikiem siły hasła i automatyczną synchronizacją keychain" width="680" />
  <br />
  <sub><em>Natywne okno zmiany hasła domenowego z oceną siły hasła na żywo, weryfikacją polityki i automatyczną synchronizacją pęku kluczy.</em></sub>
</p>

### Pomocnik w tle, ustawienia Active Directory i powiadomienia

- Lekki proces pomocniczy zarejestrowany przez nowoczesne `SMAppService` (`popo.PasswordMonitorHelperApp`), wykonujący sprawdzanie przy logowaniu, wybudzeniu komputera, co godzinę oraz o skonfigurowanej godzinie powiadomienia.
- **Tryb prosty i zaawansowany**: Aplikacja domyślnie startuje w przejrzystym trybie prostym (zakładki Ogólne i Powiadomienia, przyciski `Ustawienia` i `Pomoc i FAQ` w pasku menu), a przełącznik **Tryb zaawansowany** w ustawieniach Ogólnych odsłania ustawienia katalogu AD, godziny ciszy, własny kalendarz świąt, logi diagnostyczne (`⌘L`) oraz opcje serwisowe.
- Automatyczny odczyt powiązanej domeny Active Directory (tylko do odczytu) wraz z konfiguracją maksymalnego wieku hasła i progu ostrzeżenia (domyślnie 7 dni).
- Konfigurowalna godzina dziennego alertu, **Godziny ciszy** (pomijają sprawdzanie w tle poza godzinami pracy, nie blokując zaplanowanego alertu), inteligentne tłumienie powiadomień podczas pracy z aplikacją oraz przycisk **Test powiadomienia**.

<p align="center">
  <img src="docs/assets/pl/settings-showcase.png" alt="Ustawienia w trybie prostym (Ogólne z przełącznikiem Trybu zaawansowanego) i zaawansowanym (Powiadomienia z kalendarzem świąt i godzinami ciszy)" width="800" />
  <br />
  <sub><em>Ustawienia w trybie prostym (po lewej: Ogólne z przełącznikiem Trybu zaawansowanego) oraz w trybie zaawansowanym (po prawej: Powiadomienia z ochroną weekendów/świąt, wyborem regionu i godzinami ciszy).</em></sub>
</p>

### Logi diagnostyczne, prywatność i natywny design macOS

- **Wbudowane okno logów**: Kolorowany podgląd zdarzeń w czasie rzeczywistym z filtrami poziomu (`Wszystkie`, `Info`, `Ostrzeżenia`, `Błędy`, `Debug`), wyszukiwaniem, trybami auto-odświeżania (`Natychmiast`, `1 minuta`, `5 minut`) oraz szybkim otwarciem w Finderze i udostępnianiem.
- **100% lokalnie, zero telemetrii**: Brak analityki, śledzenia czy wysyłania danych na zewnętrzne serwery.
- **Bezpieczeństwo z założenia**: Hasła, nowe wpisy, dane pęku kluczy ani surowe wyjście komend katalogowych nigdy nie trafiają do logów ani stdout; logi, blokady i cache mają uprawnienia tylko dla właściciela (`0600` / `0700`).
- Natywna implementacja w SwiftUI i AppKit z obsługą trybu ciemnego, jasnego i automatycznego oraz przełączaniem języka (polski / angielski) w locie.

<p align="center">
  <img src="docs/assets/pl/logs-showcase.png" alt="Lokalne okno logów diagnostycznych z filtrami poziomu, auto-odświeżaniem i informacją o prywatności" width="800" />
  <br />
  <sub><em>Wbudowane okno logów z kolorowaniem poziomów zdarzeń, wyszukiwaniem, auto-odświeżaniem i polityką braku danych osobowych.</em></sub>
</p>

### Pomoc w aplikacji, FAQ i kontekstowe rozwiązywanie problemów

- **Wbudowane okno Pomoc i FAQ (`⌘?`)**: Przeszukiwalny katalog 17 tematów z kategorii Domena i VPN, Zmiana hasła i pęk kluczy, Powiadomienia i usługa w tle, Aktualizacje oraz Ogólne — z wyjaśnieniem przyczyny, krokami naprawy, szybkimi akcjami oraz kopiowalnymi poleceniami Terminala wraz z informacją o bezpieczeństwie.
- **Kontekstowy przycisk „Rozwiązywanie problemów”**: Gdy aplikacja wykryje błąd w pasku menu, oknie zmiany hasła, Ustawieniach lub oknie O aplikacji / aktualizacji, przycisk przekierowuje bezpośrednio do właściwej instrukcji naprawy (lub do ogólnego widoku FAQ, gdy aktywnych jest kilka problemów albo wzorzec jest nieznany).
- **Typowana diagnostyka bez parsowania logów**: Zamiast przeszukiwać plik logów, aplikacja korzysta ze strukturalnej oceny diagnostycznej oraz lekkich sond uruchamianych wyłącznie na ścieżce błędu (`odutil` + osiągalność SRV LDAP), odróżniając brak VPN od zawieszonego systemowego daemona `opendirectoryd` bez narzutu w normalnej pracy.

<p align="center">
  <img src="docs/assets/pl/help-showcase.png" alt="Wbudowane okno Pomoc i FAQ z dopasowaną instrukcją naprawy zawieszonego opendirectoryd, poleceniem do skopiowania i informacją o bezpieczeństwie" width="800" />
  <br />
  <sub><em>Wbudowane okno Pomoc i FAQ z wyszukiwarką, filtrami kategorii, kontekstowym dopasowaniem problemu, kopiowalnymi poleceniami Terminala i notką bezpieczeństwa.</em></sub>
</p>

### Kryptograficznie weryfikowany auto-updater

- Bezpośrednia dystrybucja aktualizacji z wydań GitHub Releases bez zewnętrznych zależności.
- Każde archiwum aktualizacji jest przed zastąpieniem pakietu aplikacji weryfikowane kryptograficznie skrótem SHA-256 oraz podpisanym manifestem Ed25519.
- Dwa poziomy pilności: zwykłe aktualizacje (`normal`) informują dyskretnym banerem i odznaką; krytyczne (`critical`) zabezpieczają użytkownika, blokując standardowe widoki do momentu instalacji.
- Przemyślane sprawdzanie w tle z deduplikacją zapytań, dobowym (24h) cooldownem przy sukcesie i godzinnym przy błędach sieciowych.

---

## Wymagania

- **System operacyjny**: macOS 14.0 (Sonoma) lub nowszy.
- **Typ konta**: Konto mobilne lub konto powiązane z domeną Active Directory do pobierania czasu wygaśnięcia hasła na żywo oraz do zmiany hasła w aplikacji.
- **Praca offline / poza biurem**: Poza siecią firmową lub bez aktywnego VPN PasswordMonitor działa nadal, prezentując zapamiętany czas wygaśnięcia, lokalne logi oraz status konta. Zmiana hasła w domenie wymaga łączności z kontrolerem domeny (lub VPN).

---

## Instalacja

### Opcja 1: Szybka instalacja przez Terminal (Zalecane)

Wykonaj poniższe polecenie w Terminalu, aby pobrać najnowszą wersję i zainstalować aplikację w `/Applications`:

```bash
curl -fsSL https://raw.githubusercontent.com/kamilpopowicz/PasswordMonitor/main/scripts/install.sh | bash
```

### Opcja 2: Ręczne pobranie

1. Pobierz pliki `PasswordMonitor.app.zip` oraz `PasswordMonitor.app.zip.sha256` ze strony [Najnowszego wydania GitHub](https://github.com/kamilpopowicz/PasswordMonitor/releases/latest).
2. (Opcjonalnie) Zweryfikuj integralność archiwum w Terminalu:
   ```bash
   shasum -a 256 -c PasswordMonitor.app.zip.sha256
   ```
3. Rozpakuj plik `PasswordMonitor.app.zip` i przenieś aplikację `PasswordMonitor.app` do katalogu `/Applications`.

### Uwaga dotycząca Gatekeepera

Pakiety z bezpośredniej dystrybucji są podpisywane w trybie ad-hoc. Przy pierwszym uruchomieniu mechanizm Gatekeeper systemu macOS może wyświetlić komunikat o niemożności weryfikacji dewelopera.

Aby otworzyć aplikację:
- Kliknij `PasswordMonitor.app` w `/Applications` **prawym przyciskiem myszy** (lub z klawiszem Control) → wybierz **Otwórz** → potwierdź przyciskiem **Otwórz**.
- Alternatywnie zdejmij atrybut kwarantanny poleceniem w Terminalu:
  ```bash
  xattr -dr com.apple.quarantine /Applications/PasswordMonitor.app
  ```

### Włączanie pomocnika w tle

Aby zapewnić automatyczne sprawdzanie wygasania i planowe powiadomienia, gdy okno paska menu jest zamknięte:
1. Otwórz **Ustawienia systemowe** → **Ogólne** → **Logowanie i rozszerzenia**.
2. W sekcji **Pozwalaj w tle** upewnij się, że przełącznik przy **PasswordMonitor** jest włączony.

---

## Rozwiązywanie problemów i FAQ

<details>
<summary><strong>Gatekeeper macOS blokuje uruchomienie PasswordMonitor</strong></summary>

Ponieważ pakiety z bezpośredniej dystrybucji są podpisywane w trybie ad-hoc (bez płatnego certyfikatu Apple Developer ID), system macOS oznacza pobrane pliki atrybutem kwarantanny.
- **Rozwiązanie**: Wejdź w **Ustawienia systemowe** → **Prywatność i ochrona** → przewiń do sekcji **Ochrona** → kliknij **Otwórz mimo to**. Możesz też wykonać w Terminalu:
  ```bash
  xattr -dr com.apple.quarantine /Applications/PasswordMonitor.app
  ```
</details>

<details>
<summary><strong>Połączenie z VPN jest aktywne, ale aplikacja nadal zgłasza brak połączenia z domeną (PM-AD-002)</strong></summary>

Nawet gdy VPN i kontrolery domeny są osiągalne sieciowo, systemowy daemon macOS `opendirectoryd` potrafi po uśpieniu/wybudzeniu zablokować wykrywanie usługi i trzymać węzły `/Active Directory/<DOMENA>` w stanie `Offline`.
- PasswordMonitor automatycznie wykrywa ten stan podczas nieudanego odczytu AD i wyświetla w pasku menu kontekstowy przycisk **Rozwiązywanie problemów**.
- **Rozwiązanie**: Zrestartuj zawieszony proces usługi katalogowej macOS w Terminalu (system uruchamia go ponownie automatycznie po ułamku sekundy, bez zmian w haśle czy powiązaniu z domeną):
  ```bash
  sudo killall opendirectoryd
  ```
  Odczekaj 2–3 sekundy i kliknij **Sprawdź teraz** w menu aplikacji.
</details>

<details>
<summary><strong>Błąd „Domena niedostępna” (PM-PWD-003) przy sprawdzaniu lub zmianie hasła</strong></summary>

Pobieranie danych Active Directory oraz zmiana hasła wymagają bezpośredniej komunikacji z kontrolerem domeny (usługi Kerberos / LDAP / SMB).
- **Rozwiązanie**: Połącz się z siecią firmową (kabel / firmowe Wi-Fi) lub uruchom klienta VPN. Po nawiązaniu połączenia kliknij **Sprawdź teraz** w menu aplikacji.
</details>

<details>
<summary><strong>Pęk kluczy macOS po zmianie hasła nadal prosi o stare hasło</strong></summary>

Po zmianie hasła w Active Directory lokalny plik pęku kluczy `login.keychain-db` musi zostać zsynchronizowany z nowym hasłem logowania.
- PasswordMonitor wykonuje tę aktualizację automatycznie zaraz po pomyślnej zmianie hasła.
- Jeśli pęk kluczy był zablokowany (`PM-KCH-004`) lub wymagał ponownej autoryzacji (`PM-KCH-005`), skorzystaj z karty synchronizacji pęku kluczy w oknie potwierdzenia lub dokonaj synchronizacji w **Ustawieniach systemowych → Touch ID i hasło**.
</details>

<details>
<summary><strong>Gdzie zapisywane są logi aplikacji i co oznaczają kody diagnostyczne?</strong></summary>

- Logi aplikacji są zapisywane wyłącznie lokalnie w pliku:
  `~/.password_monitor.log`
- Dostęp do plików logów jest ograniczony wyłącznie do bieżącego użytkownika (`chmod 0600`) i logi nie są nigdzie wysyłane.
- Wprowadzane hasła, sekrety i wrażliwe parametry komend domenowych są rygorystycznie pomijane w logach. Błędy operacji korzystają ze stałych kodów diagnostycznych:
  - `PM-AD-001` – `PM-AD-005` / `PM-AD-TIMEOUT`: Powiązanie z AD, zawieszony węzeł `opendirectoryd`, osiągalność VPN/DC, nieaktualny cache lub wygasłe poświadczenia
  - `PM-HLP-001` / `PM-NTF-001`: Wyłączony pomocnik w tle lub brak uprawnień macOS do powiadomień
  - `PM-PWD-001`: Niepoprawne bieżące hasło
  - `PM-PWD-002`: Nowe hasło nie spełnia wymagań polityki złożoności domeny
  - `PM-PWD-003`: Kontroler domeny nieosiągalny / brak połączenia z VPN
  - `PM-PWD-010`: Zmiana hasła anulowana lub przekroczono limit czasu
  - `PM-KCH-001` – `PM-KCH-008`: Kody statusu dostępu, blokady i synchronizacji pęku kluczy
</details>

---

## Linki do dokumentacji

- [CONTRIBUTING.md](CONTRIBUTING.md) — Przewodnik dla programistów, Theme Guard, testy i zasady PR
- [SECURITY.md](SECURITY.md) — Polityka bezpieczeństwa, zgłaszanie podatności, model zaufania aktualizatora
- [RELEASE.md](RELEASE.md) — Automatyzacja wydań, proces Release Please i podpisywanie manifestów
- [changelog.md](changelog.md) — Historia zmian i informacje o wydaniach
- [LICENSE](LICENSE) — Treść licencji MIT

---

## Licencja

Projekt jest udostępniany na warunkach [Licencji MIT](LICENSE). Prawa autorskie © Kamil Popowicz.
