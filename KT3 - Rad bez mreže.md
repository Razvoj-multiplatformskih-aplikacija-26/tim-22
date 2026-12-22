**RAZVOJ MULTIPLATFORMSKIH APLIKACIJA · SOFTVERSKO INŽENJERSTVO, IV GODINA**

**KT3 · Rad bez mreže**

Objava 3\. 12\. 2026\.   ·   Rok 23\. 12\. u 23:59:59   ·   Odbrana uživo na vežbama 24\. 12\. ili kolokvijumska nedelja.   ·   20 bodova

Jedan klijent, po izboru para, radi bez mreže i oporavlja se od grešaka: mobilna aplikacija ili backoffice na desktopu, prema tome gde je rad bez mreže potrebniji u temi. Korisnik i bez veze vidi poslednje podatke, operacija napravljena bez mreže stiže na server i primenjuje se tačno jednom, a kada dva korisnika promene isto ili server odbije operaciju, postoji pravilo koje korisnik razume.

Gradivo: vežbe 26\. 11., 3\. 12\. i 10\. 12\. i predavanja 9 i 10\.

## **Polazište: KT2 i izbor klijenta**

KT3 se nadovezuje na KT2: oba Flutter klijenta rade nad serverom, sa prijavom i ulogama. KT1 i KT2 se ne boduju ponovo, a KT3 se boduje nezavisno od njih.

Par bira klijenta u kome je rad bez mreže potrebniji; odluka se boduje u stavci 1\. Mobilna aplikacija je izbor kada korisnik nosi svoje podatke sa sobom i otvara ih bilo gde. Backoffice na desktopu je izbor kada radno mesto ne sme da stane kada lokal ostane bez interneta.

Obavezno je:

* rad bez mreže u jednom klijentu: mobilna aplikacija (Android ili iOS) ili backoffice na desktopu (Windows ili macOS);

* backoffice u pregledaču i javni veb rade uz mrežu; kada veze nema, backoffice u pregledaču to kaže korisniku;

* lokalna baza u izabranom klijentu: SQLite preko paketa drift, na platformama na kojima klijent radi bez mreže;

* zajednički paketi i dalje čist Dart, sa testovima na VM-u i u pregledaču; lokalna baza i plugin stoje iza portova iz zajedničkih paketa;

* plugin iz stavke 5 kao poseban paket u plugins/, član workspace-a;

* server iz KT2, podignut Docker Compose-om, sa početnim podacima na kojima se svaka stavka može proveriti u bilo koje doba dana.

## **Šta se traži**

Stavke opisuju šta mora da važi u svakoj temi, a redovi **Zavisno od teme** gde se teme razlikuju. Par bira rešenje za svaki red koji se odnosi na njegovu temu i ugrađuje ga u kôd, a na odbrani oba člana obrazlažu izbor i bar jednu odbačenu mogućnost. Izbor isti kao u primeru je dozvoljen, uz obrazloženje iz vaše teme.

**1 · Izbor klijenta i lokalna baza kao izvor podataka**   ·   4 boda

* Odluka koji klijent radi bez mreže nosi 2 od 4 boda. U README-u piše čiji posao u temi staje bez mreže i koliko dugo, šta taj korisnik tada mora da vidi i uradi, koliko uređaja menja iste podatke i zašto drugi klijent nije izabran.

* Obrazloženje polazi od korisnika i podataka teme. Oba boda može da nosi svaki izbor, i onaj isti kao u primeru; obrazloženje preuzeto iz primera ne nosi bodove.

* Ekrani koje par odredi za rad bez mreže, bar jedan pregled i njegov detalj, čitaju podatke samo iz lokalne baze (u primeru: dnevni raspored u backoffice-u i detalj rezervacije).

* Odgovor servera se upisuje u lokalnu bazu, a ekran promenu dobija iz baze, kroz tok (Stream).

* Ekran stalno pokazuje stanje veze i vreme poslednjeg uspešnog osvežavanja. Kada osvežavanje ne uspe, poslednji podaci ostaju na ekranu, uz razlog.

* Aplikacija pokrenuta bez mreže otvara se sa prijavljenim korisnikom i poslednjim podacima.

* Posle odjave, i one bez mreže, na uređaju ne ostaju podaci te prijave, osim neposlatih operacija (stavka 4); ko se zatim prijavi na istom uređaju vidi samo ono što njegova uloga sme, bez tuđih neposlatih operacija.

**Zavisno od teme:**  
–  koji ekrani rade bez mreže, a koji namerno samo uz mrežu;  
–  šta se čuva na uređaju, u kom obliku i koliko unapred;  
–  šta se briše kada prijava istekne i šta odjava bez mreže kaže korisniku.

**Na odbrani:** svaki član brani izbor klijenta i pokazuje šta bi se u kodu promenilo da je izabran drugi; prekid veze (avionski režim, Wi-Fi ili zaustavljen server) i osvežavanje; gašenje i pokretanje bez mreže; odjava i prijava drugog korisnika.

**2 · Operacija upisa bez mreže, primenjena tačno jednom**   ·   5 bodova

* Bar jedna operacija upisa radi bez mreže (u primeru: promena statusa rezervacije u backoffice-u). Upisuje se u trajni red u lokalnoj bazi, a ekran je odmah prikazuje, uz oznaku da čeka slanje.

* Red šalje operaciju ponovo dok ne uspe, i posle gašenja i ponovnog pokretanja aplikacije. Slanje počinje bez akcije korisnika.

* Svaka operacija dobija ključ (na primer u zaglavlju Idempotency-Key) kada se upiše u red i šalje ga uz svaki pokušaj.

* Server za isti ključ i isto telo vraća sačuvan odgovor i ne pravi novi efekat; isti ključ sa drugim telom odbija.

* Pravilo ponavljanja je zapisano u repozitorijumu: koje greške red šalje ponovo, posle koliko vremena i kada staje.

**Zavisno od teme:**  
–  koja operacija ima smisla bez mreže, a koja ne sme (plaćanje, zauzimanje mesta o kome odlučuje server);  
–  čije vreme važi: kada je operacija napravljena na uređaju ili kada je stigla na server;  
–  kada red šalje (pri pokretanju, pri povratku veze, po tajmeru) i koliko dugo server pamti ključ.

**Na odbrani:** operacija bez mreže, gašenje aplikacije, povratak mreže: jedan efekat; isti zahtev dvaput sa istim ključem: isti odgovor i jedan zapis u bazi.

**3 · Sukob između korisnika i odbijena operacija**   ·   3 boda

* Dva korisnika sa dva uređaja promene isti podatak dok bar jedan nema mrežu. Važi za oba izbora klijenta: više računara u prostorijama, ili telefon i drugi korisnik (u primeru: dve recepcije menjaju istu rezervaciju).

* Kada se veza vrati, o ishodu odlučuje server, po pravilu zapisanom u repozitorijumu: koja izmena važi, koja operacija može biti odbijena i zašto. Serverski test pokriva sukob i istu nameru.

* Posle sinhronizacije svi uređaji prikazuju isto stanje.

* Kada server odbije operaciju, ona izlazi iz reda i ne šalje se ponovo, a lokalno stanje se vraća na stanje sa servera.

* Korisnik čija izmena ne važi saznaje to i razlog, i kada nije na ekranu te operacije ili je aplikacija u međuvremenu bila ugašena.

**Zavisno od teme:**  
–  pravilo sukoba: prva izmena važi, poslednja važi ili korisnik bira;  
–  koje su izmene u temi sukob, a koje ista namera (oba uređaja zabeleže isto);  
–  gde korisnik vidi odbijanje i šta može dalje.

**Na odbrani:** dve izmene istog podatka koje se isključuju, sa dva uređaja bez mreže, pa povratak veze: isto stanje na oba i poruka korisniku čija izmena ne važi; gde je pravilo zapisano.

**4 · Greške i nastavak rada**   ·   3 boda

* Poruka razlikuje „nema veze sa serverom“ od „server je odbio“ i navodi razlog, bez tehničkog teksta.

* Gde ponovni pokušaj ima smisla, ekran ga nudi; nijedan ekran ne ostaje u učitavanju bez kraja.

* Posle prekida veze usred slanja ili gašenja aplikacije rad se nastavlja: neposlate operacije ostaju u redu, a ekran pokazuje koje još čekaju slanje i koje je server odbio.

* Neposlate operacije se ne brišu tiho, ni pri odjavi ni kada prijava istekne, i ne šalju se u ime drugog korisnika koji se u međuvremenu prijavio.

**Zavisno od teme:**  
–  koje greške korisnik vidi, a koje red rešava sam;  
–  šta odjava radi sa neposlatim operacijama: šalje ih, čeka ili pita korisnika.

**Na odbrani:** zaustavljen server; prekid veze usred slanja; gašenje aplikacije sa operacijom u redu.

**5 · Sopstveni plugin za mogućnost uređaja**   ·   5 bodova

* Mogućnost uređaja koju tema koristi radi u mobilnoj aplikaciji kroz sopstveni plugin paket u plugins/, sa nativnim kodom u Kotlinu ili Swift-u. Stavka je ista bez obzira na to koji klijent radi bez mreže.

* Veza Darta i nativnog koda definisana je na jednom mestu (Pigeon ili kanal platforme).

* Aplikacija koristi mogućnost kroz port u zajedničkom paketu; plugin je adapter.

* Na platformi bez implementacije aplikacija radi i kaže korisniku da mogućnost nije dostupna; isto važi kada korisnik odbije dozvolu, ako je mogućnost traži.

* Ne računa se paket sa pub.dev koji već radi istu stvar, kao ni mogućnost koju koristi primer.

**Zavisno od teme:**  
–  koja mogućnost  
–  šta korisnik vidi kada mogućnost ne postoji ili dozvola nije data.

**Na odbrani:** nativni kôd, definicija veze i port; pokretanje na platformi bez implementacije; mala izmena uživo od nativnog koda do ekrana.

## **Izmena uživo i pitanja**

* Izmenu uživo zadaju nastavnici: na primer novo polje kroz plugin, od nativnog koda do ekrana, nova vrsta greške u pravilu ponavljanja ili drugo pravilo sukoba.

* Pitanja su o vašim odlukama: zašto baš taj klijent radi bez mreže, šta je izvor podataka za ekran, gde nastaje ključ, koje greške red šalje ponovo i zašto sopstveni plugin.

## **Predaja i odbrana**

* Rok je 23\. 12\. u 23:59:59. Ocenjuje se stanje grane main u trenutku roka, prema trenutku kada je kôd stigao na GitHub.

* Odbrana je na vežbama 24\. 12\. ili 4\. 1., a najkasnije u 2\. kolokvijumskoj nedelji (9–17. 1.). Na odbrani se pokazuje commit sa roka; izmena uživo pravi se na njemu.

* Ceo sistem radi na jednom računaru: baza i server (Docker Compose), klijent koji radi bez mreže (mobilna aplikacija na emulatoru, simulatoru ili telefonu, ili backoffice na desktopu), drugi uređaj ili druga instanca za stavku 3 i mobilna aplikacija za stavku 5\. Mreža se prekida avionskim režimom, isključivanjem Wi-Fi-ja ili zaustavljanjem servera.

* Odbrana je uvek uživo: kratka demonstracija, izmena uživo i pitanja. Provere iz redova Na odbrani biraju nastavnici; par mora da može da pokaže svaku. Oba studenta brane ceo sistem. Član dobija bodove za stavku koja radi i čiji kôd i odluke ume da objasni; bodovi članova mogu da se razlikuju.

* Na odbrani se pitaju predavanja 9 (Kôd specifičan za platformu) i 10 (Sinhronizacija podataka između uređaja). Predavanja 11 i 12 su održana pre roka, ali su gradivo KT4.

* Stavka nosi pune bodove kada radi svaka njena tačka; tačka koja ne radi, ili koju član ne ume da objasni, umanjuje bodove stavke. Bez odbrane nema bodova ni nadoknade.

Primer:  [**Rafstoran**](https://github.com/Razvoj-multiplatformskih-aplikacija-26/Rafstoran), tagovi week-09 (backoffice bez mreže), week-10 (red operacija) i week-11 (plugin); ceo KT3 u tagu checkpoint-3 posle vežbi 10\. 12\.   ·   Specifikacija:  [**Projektni zadatak**](https://docs.google.com/document/d/1om8fsrB9q9fsa8UNR8raVVx5CQV_WZmGWixYGVu8ehI/edit?usp=share_link)

| Do roka, 23\. 12\. u 23:59:59 Kôd na grani main. README: izabrani klijent i obrazloženje (stavka 1), pokretanje iz čistog klona, demo nalozi i kako se proverava rad bez mreže. Zapisana pravila ponavljanja (stavka 2), sukoba i odbijanja (stavka 3). |
| :---- |

