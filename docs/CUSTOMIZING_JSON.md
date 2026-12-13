# Ghid Personalizare `HelperQuestions.json`

Fișierul [`MoonLoader/config/HelperQuestions.json`](../MoonLoader/config/HelperQuestions.json) îți permite să modifici toate întrebările, răspunsurile, mesajele de intro și codurile de referință fără a atinge codul Lua.

---

## Structura fișierului

| Cheie | Tip | Rol |
| :--- | :--- | :--- |
| `_info` | string | Notă informativă (ignorată de mod). |
| `INTRO_SECTIONS` | array | Secțiunile din tab-ul **Intro & Reguli** (`{TESTER}` este înlocuit automat cu numele testerului din SA:MP). |
| `QC_INTRO` | string | Mesajul introductiv pentru **Curiozitate (QC)**. |
| `QC_QUESTIONS` | array | Întrebările din tab-ul **Curiozitate (QC)**. |
| `QT_INTRO` | string | Mesajul introductiv pentru **Teorie (QT)**. |
| `QT_QUESTIONS` | array | Întrebările și răspunsurile pentru **Teorie (QT)**. |
| `QP_QUESTIONS` | array | Scenariile și răspunsurile pentru **Practic (QP)**. |
| `REFERENCE_CODES` | object | Textele și valorile pentru `penalties` (`0.5`, `0.5GO`, `1`, `1TmpTT`, `1TmpTP`) și `transitions` (`PrTT`, `PrTP`, `PiTT`, `PiTP`, `FrT`). |
| `CODE_DEFINITIONS` | object | Definițiile complete afișate în `.txt` și în **Arhiva Loguri**. |

---

## Adăugarea unei întrebări în `QT_QUESTIONS` sau `QP_QUESTIONS`

Deschide `MoonLoader\config\HelperQuestions.json`, mergi la finalul listei **`QT_QUESTIONS`** (sau **`QP_QUESTIONS`**), adaugă o virgulă după ultimul `}` și inserează blocul nou înainte de `]`:

```json
    },{
      "id":"QT11",
      "rid":"RT11",
      "hint":"Optional: badge galben doar in GUI",
      "q":"Care este comanda pentru a raspunde la o intrebare /n?",
      "a":"Comanda este /nr."
    }],
```

### Câmpuri suportate
- **`id`** *(obligatoriu)* — Identificator unic (`"QT11"`, `"QT10B"`, `"QP14"`).
- **`rid`** *(opțional)* — Codul afișat în panoul **Răspuns Corect** (`"RT11"`, `"RP14"`; dacă lipsește, modul folosește `"R" + id`).
- **`hint`** *(opțional)* — Badge galben vizibil doar testerului în GUI (ex. `"Cere 2 variante"`, `"Intrebare capcana"`).
- **`q`** *(obligatoriu)* — Întrebarea trimisă pe chat.
- **`a`** *(obligatoriu)* — Răspunsul corect afișat în GUI și trimis opțional pe chat.

---

## Adăugarea unei întrebări în `QC_QUESTIONS`

```json
    },{
      "id":"QC6",
      "q":"Cate ore petreci zilnic pe server?"
    }],
```

---

## Reguli de sintaxă JSON (important!)
1. **Fără virgulă după ultimul element:** ultimul obiect dintr-o listă trebuie să se termine cu `}]`, nu `},]`.
2. **Ghilimele în interiorul textului:** escapează-le cu `\"`, de exemplu `"Ce este \"Servieta\"?"`.
3. **Fără diacritice:** folosește caractere ASCII (`a, i, s, t`), deoarece fonturile ImGui în SA:MP afișează diacriticele ca `?`.
4. **Fără Enter-uri brute în stringuri:** fiecare linie din `q` sau `a` trebuie să fie pe un singur rând în JSON.

---

## Reîncărcare live & Recuperare la erori
- **Reîncărcare fără restart:** scrie **`/testlogreload`** (sau **`/testlog reload`**) în chat-ul SA:MP, sau apasă **`Reîncarcă JSON`** în **Setări HUD**.
- **Protecție la JSON invalid:** dacă fișierul are o eroare de sintaxă, modul **nu crapă** — păstrează datele valide anterioare și afișează eroarea în **Setări HUD** și în chat.
- **Auto-creare & Reset:** dacă ștergi `HelperQuestions.json`, modul îl recreează automat la pornire sau la `/testlogreload`. Din **Setări HUD → Resetează JSON Default** poți reveni oricând la întrebările originale (cu confirmare dublă).
