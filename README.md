# CRIMSON Helper TestLog Studio

![SA:MP](https://img.shields.io/badge/SA%3AMP-0.3.7--R1-crimson?style=flat-square)
![MoonLoader](https://img.shields.io/badge/MoonLoader-0.26.5--beta-1f2937?style=flat-square)
![mimgui](https://img.shields.io/badge/UI-mimgui%201.7.1-0ea5e9?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-22c55e?style=flat-square)

Mod complet pentru **MoonLoader (SA:MP)** dedicat testerilor de Helper de pe comunitatea **CRIMSON**, construit cu o interfață modernă tip **Launcher Studio** (`mimgui`), flux ghidat pe faze (**Intro → QC → Teorie → Practic**), counter automat `x/3`, cronometru, captură conversație în timp real, detector AFK, arhivă pentru admini, **Discord Webhook** și fișier `.json` modificabil fără restart.

![CRIMSON Helper Studio — Splash & Meniu Hamburger](docs/media/demo-splash-menu.gif)

---

## Cuprins
1. [Funcționalități cheie](#-funcționalități-cheie)
2. [Cerințe & Instalare](#-cerințe--instalare)
3. [Ghid de Utilizare](#-ghid-de-utilizare)
4. [Sistemul de Counter (x/3) & Coduri de Referință](#-sistemul-de-counter-x3--coduri-de-referință)
5. [Modificarea Întrebărilor (HelperQuestions.json)](#-modificarea-întrebărilor-helperquestionsjson)
6. [Arhiva Loguri & Discord Webhook](#-arhiva-loguri--discord-webhook)
7. [Testare & Depanare](#-testare--depanare)

---

## Funcționalități cheie
- **CRIMSON Helper Studio UI:** Loading splash screen cu detectarea numelui testerului, meniu **Hamburger (`☰`)** pop-up cu navigare pe tab-uri, badge-uri de stare, toast-uri animate, **Mini-HUD** flotant și fonturi **Montserrat**.
- **Auto-detectare Tester:** Preia automat nickname-ul jucătorului din SA:MP (înlocuind `{TESTER}` în secțiunea de prezentare), cu opțiune de editare manuală sau buton `Auto`.
- **Chat Queue & Protecție SA:MP:** Auto-împărțire pe cuvinte întregi (`92` caractere minus prefix), selector de canal/prefix chat, delay configurabil și protecție pentru comenzi (`/n`, `/deletead`) pe chat normal.
- **Focus Stage (`QT` & `QP`):** Inele radiale pentru scor (`x/3`) și cronometru (`60s TT` / `5m TP`), comparație **side-by-side** între conversația din chat și răspunsul corect, plus scurtături tastatură (`←` / `→`, `Enter`, `Esc`).
- **Captură Conversație Completă:** Înregistrează atât mesajele **Candidatului** (`[Candidat]`, albastru + flash cyan), cât și mesajele scrise manual de **Tester** (`[Tester]`, portocaliu), filtrând automat replicile trimise de mod.
- **Guardrails & Dublă Confirmare:** Blochează codurile greșite de fază (ex. `0.5GO` sau `PrTP` în `TEORETIC`), cere confirmare înainte de fiecare depunctare/tranziție și trece automat la următoarea întrebare după evaluare.
- **Detector AFK & Selector `Lângă mine`:** Detectează automat pauza candidatului (`>= 3s`) cu alertă sonoră și înregistrare în log; scanează jucătorii pe o rază de `25m` pentru selectare rapidă.
- **Fișier `.json` extern cu Hot-Reload:** Întrebările, intro-ul și codurile pot fi editate în `MoonLoader\config\HelperQuestions.json` și reîncărcate live cu `/testlogreload`.
- **Arhivă Loguri & Discord Webhook:** Salvează automat `.txt` cu definițiile complete ale codurilor, include viewer dedicat pentru admini și trimite asincron Embed + fișier `.txt` pe Discord.

---

## Cerințe & Instalare

### Cerințe
- **GTA San Andreas 1.0 US** + **SA:MP 0.3.7-R1**
- **SAMPFUNCS v5.4.1+** & **MoonLoader v0.26.5-beta**
- Biblioteci MoonLoader (`MoonLoader\lib\`):
  - `mimgui` (`v1.7.1+`)
  - `samp.events`
  - `dkjson`
  - `effil` *(opțional, necesar doar pentru Discord Webhook asincron)*
  - `fAwesome5` + fontul `MoonLoader\resource\fonts\fa-solid-900.ttf`

### Instalare
1. Copiază folderul **`MoonLoader`** din acest repository direct peste folderul **`MoonLoader`** al jocului:
   - `MoonLoader/HelperTestLog.lua`
   - `MoonLoader/config/HelperQuestions.json`
   - `MoonLoader/resource/fonts/Montserrat-Medium.ttf`
   - `MoonLoader/resource/fonts/Montserrat-SemiBold.ttf`
   - `MoonLoader/resource/fonts/Montserrat-Bold.ttf`
2. Pornește SA:MP și verifică în chat mesajul de confirmare:
   `[HelperTestLog] Incarcat! Foloseste /testlog sau F9 pentru GUI, /testlogreload pentru JSON.`

---

## Ghid de Utilizare

### 1. Deschidere & Meniul Hamburger (`☰`)
- Deschide sau închide interfața cu **`/testlog`** sau tasta **`F9`**.
- Apasă iconița **`☰`** din stânga sus pentru a deschide meniul de navigare (`Intro & Reguli`, `Curiozitate (QC)`, `Teorie (QT)`, `Practic (QP)`, `Log & Arhiva`, `Setari HUD`, `Clear Sesiune`).
- În dreapta sus ai selectorul rapid de **Candidat** (unde poți introduce numele, prelua după ID sau folosi **`Lângă mine`**), butonul de **Mini-HUD** și butonul de închidere.

![Meniul Hamburger Pop-up](docs/media/02-hamburger-menu.png)

### 2. Intro & Reguli + Curiozitate (`QC`)
- Tab-urile **Intro & Reguli** și **Curiozitate (QC)** afișează doar butoane curate, fără text aglomerat pe ecran.
- Apasă butonul dorit pentru a trimite secțiunea/întrebarea pe chat (cu auto-împărțire anti-flood).
- **Preview text la hover (5s):** Dacă ții mouse-ul pe oricare buton timp de **5 secunde**, apare un tooltip cu textul complet care va fi trimis.

![Intro & Reguli — Preview la Hover 5s](docs/media/03-intro-hover-preview.png)

### 3. Focus Stage (`QT` / `QP`) & Fluxul de Testare
- Navighează între întrebări cu **`‹` / `›`**, cu săgețile **`←` / `→`** de pe tastatură sau din selectorul **`QT3 (3/18) ▾`** (de unde poți trimite și **`+ Întrebare Extra`** ad-hoc).
- Apasă **`Trimite pe chat`**: întrebarea primește status **`În curs`**, pornește cronometrul (`60s` în Teoretic, `5m` în Practic) și se activează captura conversației.
- Cronometrul **nu** se oprește la mesajele candidatului — acesta continuă până apeși **`Corect →`**, aplici o depunctare sau îl pui pe pauză manual.

![Focus Stage — Teorie & Conversație](docs/media/01-focus-stage.png)

#### Flux complet: Trimite întrebare → Conversație → Depunctare → Următoarea întrebare
![Demo Flux Testare](docs/media/demo-test-flow.gif)

### 4. Dublă Confirmare & Mini-HUD
- Orice depunctare sau cod de tranziție (`PrTT`, `PrTP`, `PiTT`, `PiTP`, `FrT`) deschide fereastra de **Confirmare** (poți confirma cu click sau **`Enter`**, ori anula cu **`Esc`**).
- După confirmarea unei depunctări (când nu se atinge `3/3`) sau la apăsarea **`Corect →`**, modul te mută automat la **următoarea întrebare**.
- Dacă vrei vizibilitate maximă pe ecran în timpul testului practic, apasă butonul de restrângere din header pentru **Mini-HUD**:

| Dublă Confirmare Depunctare | Mini-HUD Flotant |
| :---: | :---: |
| ![Dublă Confirmare](docs/media/04-confirm-penalty.png) | ![Mini-HUD](docs/media/07-mini-hud.png) |

---

## Sistemul de Counter (`x/3`) & Coduri de Referință

Testul este împărțit în două faze independente (**TEORETIC** și **PRACTIC**), fiecare cu propriul counter `0/3 → 3/3`.

| Cod | Fază permisă | Efect Counter | Comportament automat |
| :--- | :--- | :---: | :--- |
| **`0.5`** | Teoretic & Practic | `+0.5/3` | Marchează întrebarea `[X]`, trimite mesajul (și răspunsul corect dacă e activat), avansează la următoarea întrebare. |
| **`0.5GO`** | Doar **Practic** | `+0.5/3` | Depunctare gramatică / ortografie; blocat în `TEORETIC` prin guardrail. |
| **`1`** | Teoretic & Practic | `+1/3` | Marchează întrebarea `[X]`, trimite mesajul (și răspunsul corect dacă e activat), avansează la următoarea întrebare. |
| **`1TmpTT`** | Doar **Teoretic** | `+1/3` | Timp expirat `60s`; la `00:00` poate deschide automat pop-up-ul de confirmare. |
| **`1TmpTP`** | Doar **Practic** | `+1/3` | Timp expirat `5m`; la `00:00` poate deschide automat pop-up-ul de confirmare. |
| **`PrTT`** | Doar **Teoretic** (`< 3/3`) | Resetează la `0/3` | Salvează scorul Teoretic (`PROMOVAT`), resetează counterul la `0/3`, comută automat pe tab-ul `QP` și pornește bannerul de tranziție. |
| **`PrTP`** | Doar **Practic** (`< 3/3`) | Finalizează | Salvează scorul Practic (`PROMOVAT`), marchează testul `PROMOVAT` și salvează log-ul. |
| **`PiTT`** | Doar **Teoretic** | Setează `3/3` | Picat Teoretic (`FINALIZAT`); dacă exista o întrebare activă neevaluată, o marchează `[X]`. |
| **`PiTP`** | Doar **Practic** | Setează `3/3` | Picat Practic (`FINALIZAT`); dacă exista o întrebare activă neevaluată, o marchează `[X]`. |
| **`FrT`** | Teoretic & Practic | Setează `3/3` | Fraudare / tentativă de fraudare (`180 zile` interdicție); leagă codul `FrT` de întrebarea activă și o marchează `[X]`. |

> **Auto-Fail la `3/3`:** Dacă o depunctare duce scorul la **`3/3`**, modul aplică automat **`PiTT`** (în Teoretic) sau **`PiTP`** (în Practic), trimite mesajul de picare pe chat și finalizează testul.

---

## Modificarea Întrebărilor (`HelperQuestions.json`)

La prima pornire, modul creează automat fișierul **`MoonLoader\config\HelperQuestions.json`** (inclus și în acest repo). Poți adăuga, șterge sau edita întrebări, răspunsuri, texte de intro și mesaje ale codurilor **fără să modifici codul `.lua`**.

![Setări HUD & Status JSON Extern](docs/media/05-settings-json.png)

### Exemplu rapid — adăugare întrebare în `QT_QUESTIONS`
```json
    },{
      "id":"QT11",
      "rid":"RT11",
      "hint":"Intrebare noua",
      "q":"Care este comanda pentru a intra ON-DUTY?",
      "a":"Comanda este /hod."
    }],
```

### Hot-Reload în joc (fără restart)
1. Salvezi modificările în `MoonLoader\config\HelperQuestions.json`.
2. În SA:MP scrii **`/testlogreload`** (sau **`/testlog reload`**), ori apeși **`Reîncarcă JSON`** din **Setări HUD**.

![Demo Modificare & Hot-Reload JSON](docs/media/demo-json-reload.gif)

📖 Vezi ghidul complet cu toate câmpurile, regulile de sintaxă și recuperarea la erori în **[docs/CUSTOMIZING_JSON.md](docs/CUSTOMIZING_JSON.md)**.

---

## Arhiva Loguri & Discord Webhook

- Fiecare test se salvează automat în `MoonLoader\HelperTestLogs\YYYY-MM-DD_HH-MM_<Candidat>.txt` cu **definițiile complete** ale codurilor aplicate, conversația completă și incidentele AFK.
- În tab-ul **Log & Arhiva → Arhiva Loguri**, adminii pot încărca orice fișier `.txt` primit de la testeri pentru a vedea raportul formatat complet, copia rezumatul sau trimite pe Discord.

![Arhiva Loguri — Vizualizare Admin](docs/media/06-log-archive.png)

> **Notă de securitate:** Webhook-ul tău de Discord și preferințele personale se salvează local în `MoonLoader/config/HelperTestLog.json`, care este **exclus automat** din Git prin `.gitignore`. Nu publica niciodată URL-ul de Webhook într-un repository public.

---

## Testare & Depanare

- Lista completă de verificare în joc este disponibilă în **[docs/TESTING_CHECKLIST.md](docs/TESTING_CHECKLIST.md)**.

### Probleme frecvente
| Problemă | Soluție |
| :--- | :--- |
| **Iconițele apar ca `[]` sau `?`** | Verifică să existe `MoonLoader\lib\fAwesome5.lua` și `MoonLoader\resource\fonts\fa-solid-900.ttf`. |
| **Eroare la încărcarea `HelperQuestions.json`** | Ai o virgulă în plus/lipsă sau ghilimele neescapate (`\"`) în JSON. Modul păstrează datele valide și arată eroarea în **Setări HUD**; repară fișierul și dă `/testlogreload` sau folosește **`Resetează JSON Default`**. |
| **Nu se trimite pe Discord** | Verifică existența `libeffil.dll` / `effil` și ca URL-ul să înceapă cu `https://discord.com/api/webhooks/...`. |
| **Nu capturează răspunsul candidatului** | Asigură-te că ai completat corect numele candidatului în header (sau prin `Lângă mine`) și că ai apăsat **`Trimite pe chat`** pe întrebarea curentă. |
