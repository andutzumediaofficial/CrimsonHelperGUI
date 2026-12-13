# Checklist de Testare în SA:MP

Folosește această listă pentru a verifica rapid toate funcționalitățile modului **CRIMSON Helper TestLog Studio** după instalare sau după modificări.

---

## 1. Pornire, Splash & Meniu Hamburger
- [ ] La intrarea în SA:MP apare în chat: `[HelperTestLog] Incarcat! Foloseste /testlog sau F9...`
- [ ] `/testlog` și tasta `F9` deschid/închid fereastra fără erori în `moonloader.log`.
- [ ] La prima deschidere, **Splash Screen-ul** se randează complet peste toată fereastra (fără butoane vizibile prin el) și face fade-in lin spre interfață.
- [ ] Click pe butonul **`☰`** deschide meniul pop-up sub header; selectarea unui tab închide automat meniul.
- [ ] Numele testerului este detectat automat din SA:MP (verifică secțiunea `2. Prezentare Tester` din **Intro & Reguli**).

## 2. Intro & Reguli + Curiozitate (`QC`)
- [ ] Tab-urile **Intro & Reguli** și **Curiozitate (QC)** afișează doar butoane curate.
- [ ] Ținând mouse-ul **5 secunde** pe un buton apare tooltip-ul cu textul complet.
- [ ] Click pe un buton trimite mesajul pe chat cu auto-împărțire pe cuvinte întregi (fără tăieri `...` din partea serverului).

## 3. Focus Stage (`QT` / `QP`), Cronometru & Captură Chat
- [ ] Selectarea candidatului din **`Lângă mine`** (`< 25m`) sau manual după ID/nume actualizează pill-ul din header.
- [ ] Apăsarea **`Trimite pe chat`** marchează întrebarea **`În curs`** (albastru), pornește timerul (`60s` TT / `5m` TP) și salvează `.txt`.
- [ ] Mesajele candidatului apar cu **`[Candidat]`** (albastru + flash cyan), iar mesajele scrise manual de tine cu **`[Tester]`** (portocaliu), fără dublarea mesajelor automate ale modului.
- [ ] Timerul **nu** se oprește când candidatul trimite un mesaj (continuă pentru răspunsuri din mai multe mesaje).
- [ ] **`Corect →`** oprește timerul, marchează întrebarea **`Corect`** (verde) și trece automat la următoarea întrebare.
- [ ] Butonul **`•••` / Mini-HUD** restrânge fereastra în bara flotantă și **`Extinde`** o readuce normal.

## 4. Depunctări, Guardrails, `3/3` & `FrT`
- [ ] În faza `TEORETIC`, codurile de practic (`0.5GO`, `1TmpTP`, `PrTP`, `PiTP`) sunt blocate cu pop-up de avertizare.
- [ ] Aplicarea unei depunctări (`0.5`, `1`, `1TmpTT`) deschide modalul de dublă confirmare, oprește timerul, actualizează inelul `x/3` și **trece automat la următoarea întrebare**.
- [ ] La atingerea `3/3`, modul declanșează automat **`PiTT`** / **`PiTP`** și finalizează testul.
- [ ] **`PrTT`** salvează scorul Teoretic, resetează counterul la `0/3`, afișează bannerul de tranziție și comută pe `QP`.
- [ ] **`FrT`** (Fraudare) marchează întrebarea activă ca **`[X]`** (nu `[OK]`) și finalizează testul cu `3/3`.

## 5. AFK, JSON Hot-Reload, Arhivă & Discord
- [ ] Când candidatul pune jocul pe pauză (`>= 3s`), apare badge-ul roșu **`AFK Xs!`**, se aude alerta sonoră și incidentul se loghează.
- [ ] Editarea `MoonLoader\config\HelperQuestions.json` + **`/testlogreload`** actualizează imediat numărul de întrebări fără restart.
- [ ] Un JSON invalid nu blochează modul și afișează eroarea în **Setări HUD**.
- [ ] Tab-ul **Log & Arhiva → Arhiva Loguri** încarcă fișierele `.txt` cu definiții complete și conversație.
- [ ] Butonul **`Test`** și **`Trimite pe Discord`** trimit Embed + fișier `.txt` fără blocarea jocului.
