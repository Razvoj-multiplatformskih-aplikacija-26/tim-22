<p align="center">
  <img src="docs/assets/automatch-hero.svg" alt="AutoMatch. Koncept mobilnog ekrana sa karticom automobila, filterima i čuvanjem favorita." width="100%">
</p>

<h1 align="center">AutoMatch · Tinder swipe za kola</h1>

<p align="center">
  <strong>Manje skrolovanja. Više dobrih izbora.</strong><br>
  Podesi kriterijume, prevuci karticu i sačuvaj automobile koji ti stvarno odgovaraju.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-mobilna_aplikacija-02569B?style=flat-square&amp;logo=flutter&amp;logoColor=white" alt="Planirano: mobilna aplikacija u Flutteru">
  <img src="https://img.shields.io/badge/Dart-zajedni%C4%8Dki_domen-0175C2?style=flat-square&amp;logo=dart&amp;logoColor=white" alt="Planirano: zajednički domenski kod u Dartu">
  <img src="https://img.shields.io/badge/status-koncept_i_plan-FF695C?style=flat-square" alt="Status: koncept i plan">
  <img src="https://img.shields.io/badge/RMA-tim_22-182433?style=flat-square" alt="Razvoj multiplatformskih aplikacija, tim 22">
</p>

> **Faza projekta:** KT2. Mobilna aplikacija i backoffice koriste zajednički Dart domen i čitaju i menjaju oglase preko Relic servera i PostgreSQL baze. [Projektni zadatak](Projektni%20zadatak%20-%20Razvoj%20multiplatformskih%20aplikacija.docx)

## Pokretanje KT2

Potrebni su Docker Compose, Flutter sa Dart 3.12 i Android emulator.
Za Windows aplikaciju koristiti Visual Studio sa paketom Desktop development
with C++ i komponentom C++ ATL, koju koristi paket za bezbedno skladište.
Koristiti Flutter 3.44.x, na primer 3.44.9. Workspace dozvoljava kompatibilnu
verziju paketa `test 1.31.x` prema verziji iz Flutter SDK-a.

Iz korena repozitorijuma u PowerShell-u:

```powershell
Copy-Item .env.example .env
docker compose up --build -d
flutter pub get
```

Iz `apps/mobile` pokrenuti `flutter run` sa Android emulatorom izabranim kao
uređaj. Iz `apps/backoffice` pokrenuti jednu od ove dve komande:

```powershell
flutter run -d windows
flutter run -d chrome --web-hostname localhost --web-port 8081
```

Android emulator koristi `http://10.0.2.2:8080`, a Windows i veb
`http://localhost:8080`. Za drugačiju adresu postoji `--dart-define=API_URL=...`.
Dozvoljena adresa veb klijenta podešava se preko `WEB_ORIGIN` u `.env`.
Podrazumevani HTTP pristup služi za lokalni demo. Za HTTPS okruženje
postaviti `SECURE_COOKIE=true` i koristiti HTTPS adresu.

| Uloga | Email | Demo lozinka |
| --- | --- | --- |
| Kupac 1 | `kupac1@automatch.test` | `AutoMatchDemo24!` |
| Kupac 2 | `kupac2@automatch.test` | `AutoMatchDemo24!` |
| Osoblje | `osoblje@automatch.test` | `AutoMatchDemo24!` |

Baza dobija šemu i početne podatke pri prvom podizanju. Podaci ostaju u
Docker volumenu posle `docker compose down`. `.env` je lokalni fajl i ne
ulazi u Git. Trajanje prijave postavlja `SESSION_SECONDS`. Android i Windows
čuvaju samo token u bezbednom skladištu platforme, dok pregledač koristi
`HttpOnly` kolačić. Lozinke u bazi čuvaju se kao PBKDF2 heševi sa solju.

Za demo konkurentne rezervacije prijaviti dva kupca i otvoriti isti aktivan
oglas. Samo prvi upis uspeva. Drugi klijent prikazuje razlog i učitava
aktuelno stanje. PostgreSQL zaključava red oglasa tokom transakcije,
pa server proverava pravilo nad poslednjim stanjem. U backoffice-u
`Osveži` učitava novu rezervaciju. Gašenje servera se može pokazati
komandom `docker compose stop server`, pa osvežavanjem kataloga.

Mobilni klijent vidi javne oglase i identitet vlasnika samo za svoje
rezervacije. Osoblje vidi sve oglase i vlasnike rezervacija. API koristi
cele evre, tekstualne statuse i UTC vreme isteka prijave. Katalog se
učitava u stranicama od 50 zapisa. Fotografije su lokalni resursi, a
server čuva njihove putanje. Demo kontakt prolazi kroz serverski port
sa lažnom isporukom, što je označeno i u razgovoru.

<a id="ideja"></a>
## Tvoj sledeći auto, jedan swipe bliže

Kupovina automobila često počinje sa deset otvorenih tabova i oglasima koji se ponavljaju. **AutoMatch** pretvara tu potragu u jednostavno, interaktivno iskustvo inspirisano Tinder swipe mehanikom: prvo odrediš šta tražiš, a zatim biraš između vozila koja odgovaraju tvojim kriterijumima.

Prevlačenje ulevo preskače automobil. Prevlačenje udesno čuva ga u favoritima. Kada pronađeš pravi izbor, otvaraš detalje i možeš da zatražiš rezervaciju dostupnog vozila. **„Match” označava tvoj izbor automobila; čuvanje u favorite samo po sebi ne rezerviše vozilo.**

Ideja je namenjena ljudima koji žele da lakše pronađu i sačuvaju automobile prema svojim potrebama i budžetu, kao i osoblju koje održava ponudu i obrađuje rezervacije.

<a id="iskustvo"></a>
## Od kriterijuma do favorita

<p align="center">
  <img src="docs/assets/automatch-journey.svg" alt="Tri koraka: 1. Podesi budžet i karakteristike vozila. 2. Prevuci ulevo da preskočiš ili udesno da sačuvaš automobil. 3. Pregledaj favorite i detalje, pa zatraži rezervaciju dostupnog vozila." width="100%">
</p>

| Korak | Šta korisnik radi |
| :--- | :--- |
| **01 · Podesi kriterijume** | Bira raspon cene, marku i model, godište, kilometražu, gorivo i menjač. |
| **02 · Pronađi svoj match** | Pregleda kartice sa fotografijom, cenom i ključnim karakteristikama. Ulevo preskače, udesno čuva; iste radnje dostupne su i preko dugmadi. |
| **03 · Vrati se najboljim izborima** | Otvara sačuvana vozila, proverava detalje i dostupnost, pa za odabrano vozilo šalje zahtev za rezervaciju. |

### Šta čini osnovu aplikacije

- **Ponuda prema tvojim kriterijumima.** Filteri su polazna tačka za izbor vozila.
- **Jedno vozilo u fokusu.** Kartica izdvaja podatke potrebne za prvi izbor, dok su ostale informacije na ekranu detalja.
- **Favoriti na jednom mestu.** Sačuvani automobili ostaju dostupni za kasniji pregled i odluku.
- **Čuvanje i bez signala.** Već učitano vozilo možeš dodati u favorite ili ukloniti iz njih bez mreže; izmena se usklađuje sa serverom po povratku veze.
- **Jasna dostupnost.** Rezervaciju potvrđuje server, uz proveru da vozilo u međuvremenu nije rezervisano ili prodato.
- **Backoffice za osoblje.** Tabelarni pregled oglasa i rezervacija, pretraga, filtriranje i upravljanje statusima na većem ekranu.

<a id="zahtevi"></a>
## Šest zahteva, jedno povezano rešenje

Tema se oslanja na **oglas automobila** kao glavni domenski pojam. Rezervacija povezuje korisnički izbor sa dostupnošću vozila i poslom osoblja.

| Zahtev iz specifikacije | Kako ga AutoMatch ispunjava |
| :--- | :--- |
| **1. Najmanje dve uloge** | **Korisnik** pregleda vozila, upravlja svojim favoritima i traži rezervaciju. **Osoblje** upravlja oglasima, dostupnošću i rezervacijama kroz backoffice, uz ovlašćenja koja korisnik nema. |
| **2. Najmanje četiri stanja** | Oglas prolazi kroz stanja **nacrt, aktivan, rezervisan, prodat i povučen**. Status određuje da li je oglas javno dostupan i koje su sledeće radnje dozvoljene. |
| **3. Poslovna pravila i odluka servera** | Samo aktivan oglas može da se rezerviše, a isto vozilo može imati najviše jednu aktivnu rezervaciju. Pošto dva korisnika mogu istovremeno tražiti isto vozilo, server u jednoj transakciji proverava dostupnost i upisuje rezervaciju. |
| **4. Izmena bez mreže** | Korisnik može da doda već učitano vozilo u favorite ili ga ukloni iz njih bez interneta. Promena se čuva lokalno i sinhronizuje po povratku veze, dok rezervacija zahteva vezu i potvrdu servera. |
| **5. Posao za osoblje na većem ekranu** | Backoffice omogućava rad sa većim brojem oglasa i rezervacija kroz tabele, filtere i pretragu. Osoblje objavljuje oglase, ažurira podatke i obrađuje promene statusa vozila. |
| **6. Javni sadržaj za pretraživače** | Javni veb prikazuje katalog i pojedinačne stranice objavljenih vozila bez prijave, sa opisom, cenom, karakteristikama i dostupnošću. Sadržaj se isporučuje kao HTML koji pretraživači mogu da indeksiraju. |

### Ko može šta

| Radnja | Posetilac bez prijave | Korisnik | Osoblje |
| :--- | :---: | :---: | :---: |
| Pregled javnog kataloga i detalja vozila | ✓ | ✓ | ✓ |
| Upravljanje sopstvenim favoritima | Ne | ✓ | Ne |
| Slanje i otkazivanje sopstvene aktivne rezervacije | Ne | ✓ | Ne |
| Kreiranje, uređivanje i objavljivanje oglasa | Ne | Ne | ✓ |
| Pregled svih rezervacija i upravljanje statusima | Ne | Ne | ✓ |

Posetilac predstavlja javni pristup bez naloga; dve aplikativne uloge su korisnik i osoblje. Server proverava ovlašćenja i vlasništvo nad privatnim podacima pri svakoj zaštićenoj operaciji.

### Životni ciklus oglasa

```mermaid
stateDiagram-v2
    direction LR
    state "Nacrt" as Nacrt
    state "Aktivan" as Aktivan
    state "Rezervisan" as Rezervisan
    state "Prodat" as Prodat
    state "Povučen" as Povucen

    [*] --> Nacrt
    Nacrt --> Aktivan: Osoblje objavi oglas
    Aktivan --> Rezervisan: Server potvrdi rezervaciju
    Rezervisan --> Aktivan: Rezervacija se otkaže
    Rezervisan --> Prodat: Osoblje evidentira prodaju
    Aktivan --> Povucen: Osoblje povuče oglas
    Povucen --> Aktivan: Osoblje ponovo objavi oglas
    Prodat --> [*]
```

**Primer pravila između korisnika:** Ana i Marko pokušavaju da rezervišu isto vozilo. Ako server prvo potvrdi Aninu rezervaciju, Markov zahtev se odbija jer vozilo više nije aktivno. Dugme u aplikaciji nije dovoljna zaštita: provera i upis moraju biti jedna celina na serveru.

Nacrti i povučeni oglasi nisu javni. Aktivni, rezervisani i prodati oglasi mogu imati javnu stranicu sa jasno naznačenim statusom, ali se samo aktivni nude za novo rezervisanje. Podaci o korisniku koji je rezervisao vozilo nisu deo javne stranice.

<a id="arhitektura"></a>
## Četiri dela sistema. Zajednički Dart domen.

Arhitektura prati projektni zadatak: mobilna aplikacija, backoffice, server i javni veb dele isti domenski kod napisan u Dartu.

```mermaid
flowchart TB
    Domain["Zajednički Dart paket<br/>Modeli · stanja · poslovna pravila"]

    Mobile["Mobilna aplikacija · Flutter<br/>Filteri · swipe · favoriti"]
    Office["Backoffice · Flutter<br/>Oglasi · rezervacije · statusi"]
    Web["Javni veb<br/>Katalog · HTML stranice vozila"]
    Server["Server · Dart<br/>API · ovlašćenja · rezervacije"]
    Local[("Lokalni podaci<br/>Favoriti i izmene bez mreže")]
    Database[("Baza podataka")]

    Domain -.-> Mobile
    Domain -.-> Office
    Domain -.-> Web
    Domain -.-> Server
    Mobile <-->|API i sinhronizacija| Server
    Office <-->|API| Server
    Web <-->|Javni podaci| Server
    Mobile <--> Local
    Server <--> Database

    classDef domain fill:#123c36,stroke:#64dfbd,color:#edfff8
    classDef app fill:#182433,stroke:#8194ad,color:#f5f7fb
    classDef server fill:#452a29,stroke:#ff7768,color:#fff4f0
    class Domain domain
    class Mobile,Office,Web,Local,Database app
    class Server server
```

Isprekidane strelice označavaju korišćenje zajedničkog paketa, a pune razmenu podataka. Zajednički domen opisuje modele, stanja i pravila koja ne zahtevaju pristup bazi; server konačno proverava ovlašćenja i pravila koja zavise od podataka drugih korisnika.

| Deo | Odgovornost |
| :--- | :--- |
| **Mobilna aplikacija** | Izbor automobila kroz filtere i swipe, detalji, favoriti i zahtevi za rezervaciju. |
| **Backoffice** | Pregled ponude i rezervacija, uređivanje oglasa i upravljanje životnim ciklusom vozila. |
| **Server** | Čuvanje podataka, autentifikacija, autorizacija i dosledno sprovođenje pravila. |
| **Javni veb** | Katalog i indeksabilne stranice vozila dostupne bez prijave. |
| **Domenski paket** | Zajednički modeli kao što su oglas, filteri, favorit i rezervacija, sa pripadajućim stanjima i validacijom. |

Flutter i Dart polaze od zahteva predmeta. Konkretna baza, serverski i veb okvir biće izabrani tokom odgovarajućih kontrolnih tačaka.

### Kada nestane mreže

1. Aplikacija prikazuje prethodno učitane podatke dostupne lokalno.
2. Dodavanje ili uklanjanje favorita odmah menja lokalno stanje i označava izmenu kao nesinhronizovanu.
3. Po povratku veze aplikacija šalje izmene serveru; ponovljeno slanje iste željene vrednosti ne pravi duplikate.
4. Osvežava se dostupnost vozila. Ako je automobil prodat u međuvremenu, favorit može ostati sačuvan uz novi status, a rezervacija nije dostupna.

Uspešno poslate izmene uklanjaju se iz reda za sinhronizaciju tek posle potvrde servera. Bez mreže nema potvrđivanja rezervacije niti obećanja da je vozilo i dalje dostupno.

<a id="tim"></a>
## Tim 22

| Član | Broj indeksa | GitHub |
| :--- | :--- | :--- |
| **Nikola Mitrović** | SI 95/24 | [@MitaKrempita](https://github.com/MitaKrempita) |
| **Aljoša Kovačević** | SI 89/24 | [@v0idpointer](https://github.com/v0idpointer) |

**Predmet:** Razvoj multiplatformskih aplikacija · Softversko inženjerstvo, IV godina  
**Oznaka tima:** `tim-22` · **Grupe:** 412/413  
**Prijavljena tema:** Tinder swipe za kola · **Radni naziv aplikacije:** AutoMatch

---

<p align="center">
  <strong>AutoMatch</strong><br>
  Tvoj ukus. Tvoj budžet. Tvoj sledeći auto.
</p>
