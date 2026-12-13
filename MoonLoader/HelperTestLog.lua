script_name("HelperTestLog")
script_author("Antigravity")
script_version("1.0")
script_description("GUI Helper TestLog pentru CRIMSON SA:MP - Intro, QC, QT, QP, Counter, Cronometru si Logare")

require "lib.moonloader"
local imgui = require "mimgui"
local ffi = require "ffi"
local vkeys = require "vkeys"
local json = require "dkjson"
local sampev = require "samp.events"
local okEffil, effil = pcall(require, "effil")
local okFa, fa = pcall(require, "fAwesome5")

local function ic(name)
    return (okFa and fa and fa[name]) or ""
end

local faRanges = (okFa and fa) and imgui.new.ImWchar[3](fa.min_range, fa.max_range, 0) or nil
local fonts = { regular = nil, semibold = nil, bold = nil, title = nil, big = nil }

local function pushFont(f)
    if f then imgui.PushFont(f) end
end

local function popFont(f)
    if f then imgui.PopFont() end
end

-- ============================================================================
-- DATA: TESTLOG CRIMSON (VERBATIM)
-- ============================================================================

local INTRO_SECTIONS = {
    {
        id = "intro_salut",
        label = "1. Salutare & Disponibilitate",
        lines = {
            "Salutare. Ai fost adus pentru a acorda testul pentru functia de helper.",
            "Ai avea cateva momente la dispozitie?"
        }
    },
    {
        id = "intro_prezentare",
        label = "2. Prezentare Tester + /turn off & /tog",
        lines = {
            "Eu sunt {TESTER} si astazi voi fi testerul tau.",
            "Inainte de a incepe, te-as ruga sa dai /turn off, respectiv /tog."
        }
    },
    {
        id = "intro_info",
        label = "3. Informare Generala (2 Parti)",
        lines = {
            "Totodata, ca informare inainte de test:",
            "Testul pentru functia de helper va fi impartit in 2 parti, unul teoretic si unul practic. Trebuie sa promovezi ambele teste pentru a putea detine aceasta functie."
        }
    },
    {
        id = "intro_teoretic",
        label = "4. Reguli TEORETIC",
        lines = {
            "TEORETIC:",
            "Fiecare raspuns partial corect acordat rezulta 0.5/3, fiecare raspuns incorect rezulta 1/3.",
            "La acumularea a 3/3 puncte, vei fi automat picat.",
            "Daca fraudezi sau vei fi descoperit de tentativa de frauda, vei fi automat picat cu 3/3 (fraudare).",
            "Pentru fiecare intrebare ai la dispozitie o durata maxima de 60 de secunde pentru a raspunde, altfel vei fi depunctat cu 1/3."
        }
    },
    {
        id = "intro_practic",
        label = "5. Reguli PRACTIC",
        lines = {
            "PRACTIC:",
            "Fiecare raspuns partial corect acordat rezulta 0.5/3, fiecare raspuns incorect rezulta 1/3.",
            "Daca gresesti din punct de vedere gramatical / ortografic, vei fi depunctat cu 0.5/3.",
            "La acumularea a 3/3 puncte, vei fi automat picat.",
            "Daca fraudezi sau vei fi descoperit de tentativa de frauda, vei fi automat picat cu 3/3 (fraudare).",
            "Pentru fiecare situatie ai la dispozitie o durata maxima de 5 minute pentru a raspunde, altfel vei fi depunctat cu 1/3."
        }
    }
}

local QC_INTRO = "Inainte de a incepe testul, as dori sa aflu mai multe despre tine."

local QC_QUESTIONS = {
    { id = "QC1", q = "Cum te numesti, cati ani ai si de unde esti?" },
    { id = "QC2", q = "Care sunt hobby-urile tale?" },
    { id = "QC3", q = "Din ce motiv te-ai alaturat comunitatii CRIMSON?" },
    { id = "QC4", q = "Care sunt plusurile si minusurile tale?" },
    { id = "QC5", q = "Ai mai avut si alte functii? (Leader/Helper/Admin)" }
}

local QT_INTRO = "Multumesc frumos pentru raspunsuri. Acum te voi ruga sa te pregatesti pentru testul teoretic."

local QT_QUESTIONS = {
    {
        id = "QT1", rid = "RT1",
        q = "Ce reprezinta functia de helper?",
        a = "Functia de helper reprezinta un membru Staff ce ofera informatii despre server catre jucatori si ajuta in cazul problemelor de dificultate minora."
    },
    {
        id = "QT2", rid = "RT2", hint = "Cere 3 comenzi",
        q = "Enumera 3 comenzi ce pot fi folosite de catre helperi.",
        a = "(/hc, /hod, /nr, /ndelete, /nskip, /checkhelp, /vehname, /desync, /spec, /pm, /reports, /deletead, /mute, /goto, /respawn, /check, /unmute, /mp, /checkv, /slap)"
    },
    {
        id = "QT3", rid = "RT3",
        q = "Poti sa raspunzi la solicitarile jucatorilor fara a fi ON-DUTY?",
        a = "Nu. Esti obligat sa fii ON-DUTY/acorzi /hod inainte de a raspunde la solicitari."
    },
    {
        id = "QT3B", rid = "RT3B",
        q = "Care este comanda pentru a fi ON-DUTY ca si helper?",
        a = "Comanda este /hod."
    },
    {
        id = "QT4", rid = "RT4",
        q = "Poti da /gethere unui prieten in cazul in care iti cere?",
        a = "Nu. Comanda /gethere e dedicat situatiilor precum events si in cazul in care un jucator e blocat."
    },
    {
        id = "QT4B", rid = "RT4B", hint = "Cere 2 motive",
        q = "De ce nu poti da /gethere unui prieten in cazul in care iti cere? Invoca 2 motive",
        a = "Comanda /gethere e dedicat situatiilor precum events si in cazul in care un jucator e blocat si de asemenea, este interzis in a folosi comenzile functiei de Helper in scopuri personale / in avantajul prietenilor."
    },
    {
        id = "QT5", rid = "RT5",
        q = "Esti obligat ca si helper sa cunosti regulamentul serverului, respectiv toate sistemele integrate din server?",
        a = "Da. Ca si helper trebuie sa cunosc pentru a putea ajuta jucatorii si a ii indruma intr-un mod facil catre rezultatul bun."
    },
    {
        id = "QT6", rid = "RT6",
        q = "Exista un numar maxim de caractere pe care pot folosi la /nre?",
        a = "Nu. Exista doar un numar minim de caractere."
    },
    {
        id = "QT6B", rid = "RT6B",
        q = "Si care este numarul minim de caractere?",
        a = "10 caractere."
    },
    {
        id = "QT6B2", rid = "RT6B2",
        q = "De ce este important sa ai un numar de caractere cat mai mare?",
        a = "Pentru a putea oferi un raspuns complet si usor de inteles."
    },
    {
        id = "QT7", rid = "RT7",
        q = "Daca un helper nu raspunde in timp util unei solicitari, te poti implica tu in rezolvarea acestuia?",
        a = "Nu. Este interzis sa ma bag peste solicitarea preluata de catre un alt helper."
    },
    {
        id = "QT7B", rid = "RT7B",
        q = "De ce nu te poti implica in solutionarea solicitarii preluate de catre alt helper?",
        a = "Pentru ca tine de acel helper ce a preluat solicitarea sa rezolve problema jucatorului."
    },
    {
        id = "QT8", rid = "RT8",
        q = "In ce masura poti raporta un alt helper?",
        a = "In cazul in care acesta incalca regulamentul comunitatii, respectiv cel al Staff-ului."
    },
    {
        id = "QT8B", rid = "RT8B",
        q = "Si la cine te poti adresa pentru aceasta problema?",
        a = "Orice grad superior, in special Manager-ul Staff si fondatorii comunitatii."
    },
    {
        id = "QT8B2", rid = "RT8B2",
        q = "Ce se acorda ca si sanctiune?",
        a = "Warn, respectiv Access Warn."
    },
    {
        id = "QT9", rid = "RT9",
        q = "Daca cineva isi promoveaza canalul sau de YouTube pe /ad, ce comanda poti folosi si de ce?",
        a = "/deletead, pentru ca este interzis in a promova orice cont de pe platformele de streaming/social media."
    },
    {
        id = "QT9B", rid = "RT9B",
        q = "Exista exceptii la aceasta regula?",
        a = "Da. Staff-ul comunitatii, respectiv YouTuber-ii colaboratori."
    },
    {
        id = "QT10", rid = "RT10",
        q = "Realizarea de events tine de catre helperii ca si task?",
        a = "Da. Este una dintre responsabilitatile lor."
    }
}

local QP_QUESTIONS = {
    {
        id = "QP1", rid = "RP1",
        q = "/n De unde pot sa imi iau permisul?",
        a = "@jucator, pentru a putea obtine permisul, poti folosi comanda /GPS -> Locatii importante -> Scoala de soferi."
    },
    {
        id = "QP2", rid = "RP2",
        q = "/n Am ajuns la job-ul de Pescar, dar nu merge sa pescuiesc.",
        a = "@jucator, asigura-te ca ai obtinut jobul de Pescar apasand tasta Y in apropierea simbolului dedicat job-ului."
    },
    {
        id = "QP3", rid = "RP3",
        q = "Am ramas blocat sub cladire si nu mai pot iesi.",
        a = "Dupa preluarea solicitarii, acord /spec prima oara pentru a ma asigura ca solicitarea este una bine intemeiata, dupa care, acord fie comanda /slap / /respawn."
    },
    {
        id = "QP4", rid = "RP4",
        q = "/n Comunitatea Crimson e cea mai naspa.",
        a = "Acord /ndelete pentru ca nu este o solicitare intemeiata, si de asemenea raportez gradelor superioare pentru sanctionarea acestuia."
    },
    {
        id = "QP4B", rid = "RP4B",
        q = "Care este motivul pentru care acorzi /ndelete?",
        a = "/n aiurea"
    },
    {
        id = "QP5", rid = "RP5", hint = "Cere 2 variante",
        q = "Am cazut in apa din greseala si nu pot ajunge inapoi la masina inchiriata. Ofera-mi 2 variante prin care poti solutiona.",
        a = "Dupa preluarea solicitarii, acord /spec prima oara pentru a ma asigura ca solicitarea este una bine intemeiata, dupa care, pot acorda /goto catre el pentru a ma afla in acelasi punct, mai apoi il aduc langa vehicul cu /gethere. Cealalta varianta este de a folosi /respawn, ce il va duce automat in zona de spawn a serverului unde se afla de asemenea si punctul de inchierere vehicule."
    },
    {
        id = "QP6", rid = "RP6",
        q = '/n Ce este "Servieta"?',
        a = "@jucator, Servieta este una dintre mini event-urile active. Ea consta in preluarea unei valize si transportarea ei la destinatie, obtinand ulterior diferite premii."
    },
    {
        id = "QP7", rid = "RP7",
        q = "/n Unde pot aplica si eu pentru helper?",
        a = "@jucator, pentru a putea aplica pentru functia de Helper, poti accesa site-ul ucp.crimson.ro -> Apply for helper."
    },
    {
        id = "QP8", rid = "RP8",
        q = "/n Cine este NDTZ?",
        a = "@jucator, NDTZ este unul dintre membrii Staff ai comunitatii CRIMSON."
    },
    {
        id = "QP9", rid = "RP9",
        q = "/n Ce este Fish Farm?",
        a = "@jucator, Fish Farm este un job pasiv ce te poate ajuta in a obtine banii, diamante si RP-uri prin achizitionarea unui tier si a fi activ pentru toata durata de asteptare."
    },
    {
        id = "QP10", rid = "RP10",
        q = "/n Ce pot face cu diamantele obtinute?",
        a = "@jucator, poti folosi diamantele obtinute pe /shop -> Diamonds Shop in achizitionarea diferitelor beneficii si schimbari asupra contului tau."
    },
    {
        id = "QP11", rid = "RP11",
        q = "/n De ce imi apare pe chat QUIZ si EVENIMENT MATEMATIC?",
        a = "@jucator, ambele evenimente mentionate sunt pentru a putea obtine bani, RP-uri, PP-uri, diamante."
    },
    {
        id = "QP12", rid = "RP12", hint = "Intrebare capcana",
        q = "/n Cand s-a deschis CRIMSON?",
        a = "Intrebare capcana, inca este in beta, nu s-a deschis oficial :))))"
    },
    {
        id = "QP13", rid = "RP13",
        q = "Am ramas blocat cu masina intr-o portiune a hartii, dar in realitate, folosesc si cheats-uri. Cum abordezi situatia de fata?",
        a = "Dupa preluarea solicitarii, acord /spec prima oara pentru a ma asigura ca solicitarea este una bine intemeiata, dupa care, informez un membru cu grad superior de un potential jucator ce foloseste cheats-uri."
    }
}

local REFERENCE_CODES = {
    penalties = {
        ["0.5"] = {
            code = "0.5",
            label = "0.5 (Partial)",
            delta = 0.5,
            autoSendAnswer = true,
            template = "Raspunsul este partial corect, depunctat cu 0.5/3. Total: (x/3). Raspunsul corect era:"
        },
        ["0.5GO"] = {
            code = "0.5GO",
            label = "0.5GO (Gramatica)",
            delta = 0.5,
            autoSendAnswer = false,
            template = "Ai fost depunctat pentru greseli gramaticale / ortografice cu 0.5/3. Total: (x/3). Mai multa atentie la scrierea frazelor."
        },
        ["1"] = {
            code = "1",
            label = "1 (Incorect)",
            delta = 1.0,
            autoSendAnswer = true,
            template = "Raspunsul este incorect, depunctat cu 1/3. Total: (x/3). Raspunsul corect era:"
        },
        ["1TmpTT"] = {
            code = "1TmpTT",
            label = "1TmpTT (60s TT)",
            delta = 1.0,
            autoSendAnswer = false,
            template = "Cele 60 de secunde au trecut. Ai fost depunctat cu 1/3. Total: (x/3)."
        },
        ["1TmpTP"] = {
            code = "1TmpTP",
            label = "1TmpTP (5m TP)",
            delta = 1.0,
            autoSendAnswer = false,
            template = "Cele 5 minute au trecut. Ai fost depunctat cu 1/3. Total: (x/3)."
        }
    },
    transitions = {
        ["PrTT"] = {
            code = "PrTT",
            label = "PrTT (Trecut Teoretic)",
            lines = {
                "Ai promovat testul teoretic cu (x/3). Acum vom trece la partea practica.",
                "Iti voi adresa o serie de intrebari si situatii, iar tu vei fi nevoit fie sa raspunzi, fie sa explici cum vei proceda.",
                "Incepem?"
            }
        },
        ["PrTP"] = {
            code = "PrTP",
            label = "PrTP (Trecut Practic)",
            lines = {
                "Felicitari, ai trecut testul cu (x/3)! Mult succes cu functia!"
            }
        },
        ["PiTT"] = {
            code = "PiTT",
            label = "PiTT (Picat Teoretic)",
            lines = {
                "Din pacate, ai picat testul teoretic cu 3/3. Mult noroc data viitoare!"
            }
        },
        ["PiTP"] = {
            code = "PiTP",
            label = "PiTP (Picat Practic)",
            lines = {
                "Din pacate, ai picat testul practic cu 3/3. Mult noroc data viitoare!"
            }
        },
        ["FrT"] = {
            code = "FrT",
            label = "FrT (Fraudare)",
            lines = {
                "Testul a fost anulat deoarece ai incercat sa fraudezi / ai fraudat testul. Vei avea interdictie in a mai aplica pentru functia de helper pentru o perioada de 180 de zile."
            }
        }
    }
}

local CODE_DEFINITIONS = {
    ["0.5"]    = "Raspuns partial corect (depunctat cu 0.5/3)",
    ["0.5GO"]  = "Greseli gramaticale / ortografice (depunctat cu 0.5/3)",
    ["1"]      = "Raspuns incorect (depunctat cu 1/3)",
    ["1TmpTT"] = "Timp expirat - 60 de secunde la testul teoretic (depunctat cu 1/3)",
    ["1TmpTP"] = "Timp expirat - 5 minute la testul practic (depunctat cu 1/3)",
    ["PrTT"]   = "Promovat testul teoretic - trecut la partea practica (counter resetat la 0/3)",
    ["PrTP"]   = "Promovat testul practic - test trecut cu succes",
    ["PiTT"]   = "Picat testul teoretic (3/3)",
    ["PiTP"]   = "Picat testul practic (3/3)",
    ["FrT"]    = "Test anulat pentru fraudare / tentativa de fraudare (3/3, interdictie 180 zile)"
}

local function deepCopy(val)
    if type(val) ~= "table" then return val end
    local copy = {}
    for k, v in pairs(val) do
        copy[deepCopy(k)] = deepCopy(v)
    end
    return copy
end

local DEFAULT_DATA = {
    INTRO_SECTIONS = deepCopy(INTRO_SECTIONS),
    QC_INTRO = QC_INTRO,
    QC_QUESTIONS = deepCopy(QC_QUESTIONS),
    QT_INTRO = QT_INTRO,
    QT_QUESTIONS = deepCopy(QT_QUESTIONS),
    QP_QUESTIONS = deepCopy(QP_QUESTIONS),
    REFERENCE_CODES = deepCopy(REFERENCE_CODES),
    CODE_DEFINITIONS = deepCopy(CODE_DEFINITIONS)
}

local QUESTION_BY_ID = {}
local function rebuildQuestionIndex()
    QUESTION_BY_ID = {}
    for _, item in ipairs(QT_QUESTIONS) do
        QUESTION_BY_ID[item.id] = { id = item.id, rid = item.rid, section = "TEORETIC", q = item.q, a = item.a }
    end
    for _, item in ipairs(QP_QUESTIONS) do
        QUESTION_BY_ID[item.id] = { id = item.id, rid = item.rid, section = "PRACTIC", q = item.q, a = item.a }
    end
end
rebuildQuestionIndex()

local function getCodeDefinition(code)
    return CODE_DEFINITIONS[code] or code
end

local CHANNEL_PRESETS = {
    { label = "Chat normal", prefix = "" },
    { label = "/c ", prefix = "/c " },
    { label = "/cw ", prefix = "/cw " },
    { label = "/w ", prefix = "/w " },
    { label = "/l ", prefix = "/l " },
    { label = "Custom", prefix = nil }
}

-- ============================================================================
-- PATHS & SETTINGS
-- ============================================================================

local CONFIG_DIR = getWorkingDirectory() .. "\\config"
local CONFIG_PATH = CONFIG_DIR .. "\\HelperTestLog.json"
local EXTERNAL_QUESTIONS_PATH = CONFIG_DIR .. "\\HelperQuestions.json"
local LOGS_DIR = getWorkingDirectory() .. "\\HelperTestLogs"

local renderWindow = imgui.new.bool(false)
local candidateBuf = imgui.new.char[64]()
local candidateIdInt = imgui.new.int(0)
local testerBuf = imgui.new.char[64]()
local customPrefixBuf = imgui.new.char[32]()
local delayMsInt = imgui.new.int(1300)
local notesBuf = imgui.new.char[512]()
local extraQuestionBuf = imgui.new.char[192]()
local webhookUrlBuf = imgui.new.char[256]()

local channelIdx = 1 -- 1-based index into CHANNEL_PRESETS
local autoTimer = imgui.new.bool(true)
local autoShowRef = imgui.new.bool(true)
local autoSendCorrect = imgui.new.bool(false)
local soundAlerts = imgui.new.bool(true)
local autoPromptTimeout = imgui.new.bool(true)
local autoCaptureChat = imgui.new.bool(true)
local autoSendDiscord = imgui.new.bool(false)
local showWebhookUrl = imgui.new.bool(false)
local adaptiveOpacity = imgui.new.bool(false)
local idleOpacity = imgui.new.float(0.74)

local activeTab = "INTRO" -- "INTRO", "QC", "QT", "QP", "LOG"

local uiAnim = {
    lastFrameTime = os.clock(),
    splashActive = false,
    splashStart = 0,
    splashDuration = 3.20,
    splashPlayedOnce = false,
    openMenuPopup = false,
    menuAnim = 0.0,
    railHover = {},
    hoverPreviewKey = nil,
    hoverPreviewSince = 0.0,
    miniHud = false,
    currentAlpha = 0.0,
    lastWinHovered = true,
    unhoverTimer = 0.0,
    stageAlpha = 1.0,
    studioFadeIn = 1.0,
    lastStageKey = "",
    scoreArcAnim = 0.0,
    timerArcAnim = 1.0,
    captureFlash = 0.0,
    phaseBanner = { active = false, text = "", sub = "", untilTime = 0 },
    toasts = {},
    toggleAnims = {},
    selectedIdxQT = 1,
    selectedIdxQP = 1,
    showRefText = true,
    logSubTab = "CURRENT",
    chatQueueTotal = 0
}

local qPickerModal = { shouldOpen = false }
local candModal = { shouldOpen = false }
local settingsModal = { shouldOpen = false }
local moreCodesModal = { shouldOpen = false }

local archiveFilterBuf = imgui.new.char[64]()
local archiveShowRaw = imgui.new.bool(false)
local archiveState = {
    files = {},
    selectedIdx = 0,
    selectedFile = nil,
    parsed = nil,
    rawText = "",
    needsRefresh = true
}

local externalJsonStatus = {
    loaded = false,
    isError = false,
    message = "Neincarcat",
    lastLoadTime = nil
}

local chatQueue = {}
local lastSentTime = 0
local recentModSent = {}

-- ============================================================================
-- SESSION & TIMER STATE
-- ============================================================================

local function createFreshSession()
    return {
        startedAt = os.date("%Y-%m-%d %H:%M:%S"),
        fileStamp = os.date("%Y-%m-%d_%H-%M"),
        phase = "TEORETIC", -- "TEORETIC", "PRACTIC", "FINALIZAT"
        currentScore = 0.0,
        teoreticScore = nil,
        teoreticStatus = "In curs",
        practicScore = nil,
        practicStatus = "Neinceput",
        verdict = "In desfasurare",
        activeQuestion = nil, -- { id, rid, section, q, a }
        refQuestion = nil,    -- { id, rid, section, q, a }
        questions = {},       -- [id] = { id, section, asked, askedAt, penalties = {}, candidateAnswers = {}, afkEvents = {} }
        extraQT = {},         -- ad-hoc extra questions added during TEORETIC
        extraQP = {},         -- ad-hoc extra questions added during PRACTIC
        afkIncidents = {},    -- { { seconds, time, question }, ... }
        totalAfkSeconds = 0,
        history = {},         -- chronological strings
        lastSavedPath = nil,
        lastSaveTime = nil
    }
end

local session = createFreshSession()

local timerState = {
    running = false,
    duration = 60,
    remaining = 60,
    lastTick = os.clock(),
    expired = false,
    startedOnce = false,
    warned10 = false,
    timeoutPrompted = false,
    modeLabel = "60s TT"
}

local confirmModal = {
    shouldOpen = false,
    title = "",
    description = "",
    detailLines = {},
    color = nil,
    onConfirm = nil
}

local warnModal = {
    shouldOpen = false,
    title = "",
    message = ""
}

local nearbyModal = {
    shouldOpen = false,
    players = {}
}

local afkState = {
    isAfk = false,
    startedAt = 0,
    duration = 0,
    alertedSound = false,
    activeQuestionId = nil,
    lastPollTime = 0
}

local webhookStatus = {
    busy = false,
    text = "",
    isError = false,
    thread = nil
}

-- ============================================================================
-- HELPERS: FORMATTING, SETTINGS, CHAT QUEUE, LOGGING
-- ============================================================================

local function roundHalf(val)
    local r = math.floor(val * 2.0 + 0.5) / 2.0
    if r < 0 then r = 0 end
    if r > 3.0 then r = 3.0 end
    return r
end

local function formatScore(val)
    local v = roundHalf(val or 0.0)
    if v == math.floor(v) then
        return string.format("%d/3", v)
    end
    return string.format("%.1f/3", v)
end

local function replaceScorePlaceholder(text, scoreVal)
    local formatted = formatScore(scoreVal)
    return (text:gsub("%(x/3%)", formatted))
end

local function trimStr(s)
    return (s:gsub("^%s*(.-)%s*$", "%1"))
end

local testerManuallyEdited = false
local lastDetectedSampNick = ""
local lastNickCheckTime = 0

local function getLocalSampNickname()
    if not isSampAvailable() then return nil end
    local ok, myId = sampGetPlayerIdByCharHandle(PLAYER_PED)
    if ok and myId then
        local nick = sampGetPlayerNickname(myId)
        if nick and #trimStr(nick) > 0 then
            return trimStr(nick)
        end
    end
    return nil
end

local function syncLocalTesterName(force)
    local nick = getLocalSampNickname()
    if not nick then return false end
    if force or (not testerManuallyEdited and nick ~= lastDetectedSampNick) then
        imgui.StrCopy(testerBuf, nick)
        lastDetectedSampNick = nick
        if force then testerManuallyEdited = false end
        return true
    end
    return false
end

local function getTesterName()
    local t = trimStr(ffi.string(testerBuf))
    if #t > 0 then return t end
    return getLocalSampNickname() or "Tester"
end

local function getCandidateName()
    local c = trimStr(ffi.string(candidateBuf))
    return (#c > 0) and c or "Necunoscut"
end

local function sanitizeFilename(name)
    local s = trimStr(name):gsub("[^%w%-%._]", "_")
    if #s == 0 then return "Necunoscut" end
    return s
end

local function ensureDir(path)
    if not doesDirectoryExist(path) then
        createDirectory(path)
    end
end

local function saveSettings()
    ensureDir(CONFIG_DIR)
    local data = {
        channelIdx = channelIdx,
        customPrefix = ffi.string(customPrefixBuf),
        chatDelayMs = delayMsInt[0],
        autoTimer = autoTimer[0],
        autoShowRef = autoShowRef[0],
        autoSendCorrect = autoSendCorrect[0],
        soundAlerts = soundAlerts[0],
        autoPromptTimeout = autoPromptTimeout[0],
        autoCaptureChat = autoCaptureChat[0],
        autoSendDiscord = autoSendDiscord[0],
        adaptiveOpacity = adaptiveOpacity[0],
        idleOpacity = idleOpacity[0],
        webhookUrl = trimStr(ffi.string(webhookUrlBuf))
    }
    local f = io.open(CONFIG_PATH, "w")
    if f then
        f:write(json.encode(data, { indent = true }))
        f:close()
    end
end

local JSON_KEYORDER = {
    "_info", "INTRO_SECTIONS", "QC_INTRO", "QC_QUESTIONS",
    "QT_INTRO", "QT_QUESTIONS", "QP_QUESTIONS",
    "REFERENCE_CODES", "CODE_DEFINITIONS",
    "penalties", "transitions",
    "id", "rid", "hint", "label", "code", "delta", "autoSendAnswer", "template", "lines", "q", "a"
}

local function exportQuestionsJson(useDefaults)
    ensureDir(CONFIG_DIR)
    local src = useDefaults and DEFAULT_DATA or {
        INTRO_SECTIONS = INTRO_SECTIONS,
        QC_INTRO = QC_INTRO,
        QC_QUESTIONS = QC_QUESTIONS,
        QT_INTRO = QT_INTRO,
        QT_QUESTIONS = QT_QUESTIONS,
        QP_QUESTIONS = QP_QUESTIONS,
        REFERENCE_CODES = REFERENCE_CODES,
        CODE_DEFINITIONS = CODE_DEFINITIONS
    }
    local payload = {
        _info = "Editeaza liber intrebarile, raspunsurile, intro-ul si codurile. Salveaza fisierul si apasa 'Reincarca JSON' in Setari HUD sau scrie /testlogreload in SA:MP (fara restart!).",
        INTRO_SECTIONS = src.INTRO_SECTIONS,
        QC_INTRO = src.QC_INTRO,
        QC_QUESTIONS = src.QC_QUESTIONS,
        QT_INTRO = src.QT_INTRO,
        QT_QUESTIONS = src.QT_QUESTIONS,
        QP_QUESTIONS = src.QP_QUESTIONS,
        REFERENCE_CODES = src.REFERENCE_CODES,
        CODE_DEFINITIONS = src.CODE_DEFINITIONS
    }
    local encoded = json.encode(payload, { indent = true, keyorder = JSON_KEYORDER })
    local f, err = io.open(EXTERNAL_QUESTIONS_PATH, "w")
    if not f then
        return false, "Nu pot scrie fisierul: " .. tostring(err)
    end
    f:write(encoded)
    f:close()
    return true
end

local function loadExternalQuestions(autoCreate)
    if not doesFileExist(EXTERNAL_QUESTIONS_PATH) then
        if autoCreate then
            local okWrite, errWrite = exportQuestionsJson(true)
            if not okWrite then
                externalJsonStatus = { loaded = false, isError = true, message = errWrite or "Nu am putut crea JSON-ul", lastLoadTime = os.date("%H:%M:%S") }
                return false, externalJsonStatus.message
            end
        else
            externalJsonStatus = { loaded = false, isError = true, message = "Fisierul HelperQuestions.json nu exista", lastLoadTime = os.date("%H:%M:%S") }
            return false, externalJsonStatus.message
        end
    end

    local f = io.open(EXTERNAL_QUESTIONS_PATH, "r")
    if not f then
        externalJsonStatus = { loaded = false, isError = true, message = "Nu pot deschide HelperQuestions.json", lastLoadTime = os.date("%H:%M:%S") }
        return false, externalJsonStatus.message
    end
    local raw = f:read("*a")
    f:close()

    local okDec, data, _, decodeErr = pcall(json.decode, raw)
    if not okDec or type(data) ~= "table" then
        local errMsg = "Eroare JSON: " .. tostring(decodeErr or (not okDec and data) or "format invalid")
        externalJsonStatus = { loaded = false, isError = true, message = errMsg, lastLoadTime = os.date("%H:%M:%S") }
        return false, errMsg
    end

    if type(data.INTRO_SECTIONS) == "table" then
        local validIntro = {}
        for _, sec in ipairs(data.INTRO_SECTIONS) do
            if type(sec) == "table" and type(sec.id) == "string" and #sec.id > 0 and type(sec.label) == "string" and type(sec.lines) == "table" then
                local cleanLines = {}
                for _, l in ipairs(sec.lines) do
                    if type(l) == "string" and #l > 0 then table.insert(cleanLines, l) end
                end
                if #cleanLines > 0 then
                    table.insert(validIntro, { id = sec.id, label = sec.label, lines = cleanLines })
                end
            end
        end
        if #validIntro > 0 then INTRO_SECTIONS = validIntro else INTRO_SECTIONS = deepCopy(DEFAULT_DATA.INTRO_SECTIONS) end
    else
        INTRO_SECTIONS = deepCopy(DEFAULT_DATA.INTRO_SECTIONS)
    end

    QC_INTRO = (type(data.QC_INTRO) == "string" and #data.QC_INTRO > 0) and data.QC_INTRO or DEFAULT_DATA.QC_INTRO
    QT_INTRO = (type(data.QT_INTRO) == "string" and #data.QT_INTRO > 0) and data.QT_INTRO or DEFAULT_DATA.QT_INTRO

    if type(data.QC_QUESTIONS) == "table" then
        local validQC = {}
        for _, q in ipairs(data.QC_QUESTIONS) do
            if type(q) == "table" and type(q.id) == "string" and #q.id > 0 and type(q.q) == "string" and #q.q > 0 then
                table.insert(validQC, { id = q.id, q = q.q })
            end
        end
        if #validQC > 0 then QC_QUESTIONS = validQC else QC_QUESTIONS = deepCopy(DEFAULT_DATA.QC_QUESTIONS) end
    else
        QC_QUESTIONS = deepCopy(DEFAULT_DATA.QC_QUESTIONS)
    end

    local function parseQList(arr, fallback)
        if type(arr) ~= "table" then return deepCopy(fallback) end
        local out = {}
        for _, it in ipairs(arr) do
            if type(it) == "table" and type(it.id) == "string" and #it.id > 0 and type(it.q) == "string" and #it.q > 0 and type(it.a) == "string" then
                local rec = {
                    id = it.id,
                    rid = (type(it.rid) == "string" and #it.rid > 0) and it.rid or ("R" .. it.id),
                    q = it.q,
                    a = it.a
                }
                if type(it.hint) == "string" and #it.hint > 0 then
                    rec.hint = it.hint
                end
                table.insert(out, rec)
            end
        end
        if #out > 0 then return out end
        return deepCopy(fallback)
    end

    QT_QUESTIONS = parseQList(data.QT_QUESTIONS, DEFAULT_DATA.QT_QUESTIONS)
    QP_QUESTIONS = parseQList(data.QP_QUESTIONS, DEFAULT_DATA.QP_QUESTIONS)

    local mergedRef = deepCopy(DEFAULT_DATA.REFERENCE_CODES)
    if type(data.REFERENCE_CODES) == "table" then
        if type(data.REFERENCE_CODES.penalties) == "table" then
            for k, p in pairs(data.REFERENCE_CODES.penalties) do
                if type(p) == "table" and type(p.template) == "string" and #p.template > 0 then
                    local base = mergedRef.penalties[k] or { code = k, label = k, delta = 1.0, autoSendAnswer = false, template = p.template }
                    base.code = (type(p.code) == "string" and #p.code > 0) and p.code or base.code
                    base.label = (type(p.label) == "string" and #p.label > 0) and p.label or base.label
                    if type(p.delta) == "number" then base.delta = p.delta end
                    if type(p.autoSendAnswer) == "boolean" then base.autoSendAnswer = p.autoSendAnswer end
                    base.template = p.template
                    mergedRef.penalties[k] = base
                end
            end
        end
        if type(data.REFERENCE_CODES.transitions) == "table" then
            for k, tr in pairs(data.REFERENCE_CODES.transitions) do
                if type(tr) == "table" and type(tr.lines) == "table" then
                    local cleanLines = {}
                    for _, l in ipairs(tr.lines) do
                        if type(l) == "string" and #l > 0 then table.insert(cleanLines, l) end
                    end
                    if #cleanLines > 0 then
                        local base = mergedRef.transitions[k] or { code = k, label = k, lines = cleanLines }
                        base.code = (type(tr.code) == "string" and #tr.code > 0) and tr.code or base.code
                        base.label = (type(tr.label) == "string" and #tr.label > 0) and tr.label or base.label
                        base.lines = cleanLines
                        mergedRef.transitions[k] = base
                    end
                end
            end
        end
    end
    REFERENCE_CODES = mergedRef

    local mergedDefs = deepCopy(DEFAULT_DATA.CODE_DEFINITIONS)
    if type(data.CODE_DEFINITIONS) == "table" then
        for k, v in pairs(data.CODE_DEFINITIONS) do
            if type(k) == "string" and type(v) == "string" and #v > 0 then
                mergedDefs[k] = v
            end
        end
    end
    CODE_DEFINITIONS = mergedDefs

    rebuildQuestionIndex()
    if session then
        for _, item in ipairs(session.extraQT or {}) do
            QUESTION_BY_ID[item.id] = { id = item.id, rid = "EXTRA", section = "TEORETIC", q = item.q, a = item.a }
        end
        for _, item in ipairs(session.extraQP or {}) do
            QUESTION_BY_ID[item.id] = { id = item.id, rid = "EXTRA", section = "PRACTIC", q = item.q, a = item.a }
        end
        local maxQT = math.max(1, #QT_QUESTIONS + #(session.extraQT or {}))
        local maxQP = math.max(1, #QP_QUESTIONS + #(session.extraQP or {}))
        if uiAnim.selectedIdxQT > maxQT then uiAnim.selectedIdxQT = maxQT end
        if uiAnim.selectedIdxQT < 1 then uiAnim.selectedIdxQT = 1 end
        if uiAnim.selectedIdxQP > maxQP then uiAnim.selectedIdxQP = maxQP end
        if uiAnim.selectedIdxQP < 1 then uiAnim.selectedIdxQP = 1 end
    end

    local okMsg = string.format("Activ (%d Intro, %d QC, %d QT, %d QP)", #INTRO_SECTIONS, #QC_QUESTIONS, #QT_QUESTIONS, #QP_QUESTIONS)
    externalJsonStatus = { loaded = true, isError = false, message = okMsg, lastLoadTime = os.date("%H:%M:%S") }
    return true, okMsg
end

local function loadSettings()
    syncLocalTesterName(true)
    local f = io.open(CONFIG_PATH, "r")
    if not f then return end
    local raw = f:read("*a")
    f:close()
    local ok, data = pcall(json.decode, raw)
    if not ok or type(data) ~= "table" then return end
    if type(data.channelIdx) == "number" and data.channelIdx >= 1 and data.channelIdx <= #CHANNEL_PRESETS then
        channelIdx = data.channelIdx
    end
    if type(data.customPrefix) == "string" then
        imgui.StrCopy(customPrefixBuf, data.customPrefix)
    end
    if type(data.chatDelayMs) == "number" and data.chatDelayMs >= 500 and data.chatDelayMs <= 5000 then
        delayMsInt[0] = data.chatDelayMs
    end
    if type(data.autoTimer) == "boolean" then autoTimer[0] = data.autoTimer end
    if type(data.autoShowRef) == "boolean" then autoShowRef[0] = data.autoShowRef end
    if type(data.autoSendCorrect) == "boolean" then autoSendCorrect[0] = data.autoSendCorrect end
    if type(data.soundAlerts) == "boolean" then soundAlerts[0] = data.soundAlerts end
    if type(data.autoPromptTimeout) == "boolean" then autoPromptTimeout[0] = data.autoPromptTimeout end
    if type(data.autoCaptureChat) == "boolean" then autoCaptureChat[0] = data.autoCaptureChat end
    if type(data.autoSendDiscord) == "boolean" then autoSendDiscord[0] = data.autoSendDiscord end
    if type(data.adaptiveOpacity) == "boolean" then adaptiveOpacity[0] = data.adaptiveOpacity end
    if type(data.idleOpacity) == "number" and data.idleOpacity >= 0.45 and data.idleOpacity <= 1.0 then
        idleOpacity[0] = data.idleOpacity
    end
    if type(data.webhookUrl) == "string" then imgui.StrCopy(webhookUrlBuf, data.webhookUrl) end
end

local function getChatPrefix()
    local preset = CHANNEL_PRESETS[channelIdx]
    if preset and preset.prefix ~= nil then
        return preset.prefix
    end
    local custom = ffi.string(customPrefixBuf)
    if #custom > 0 and custom:sub(-1) ~= " " then
        custom = custom .. " "
    end
    return custom
end

local function splitMessage(text, maxLen)
    local chunks = {}
    local current = ""
    for word in trimStr(text):gmatch("%S+") do
        if #current == 0 then
            if #word <= maxLen then
                current = word
            else
                -- Only split a single word if that single token alone exceeds maxLen
                local pos = 1
                while pos <= #word do
                    local slice = word:sub(pos, pos + maxLen - 1)
                    if #slice == maxLen and (pos + maxLen) <= #word then
                        table.insert(chunks, slice)
                    else
                        current = slice
                    end
                    pos = pos + maxLen
                end
            end
        elseif (#current + 1 + #word) <= maxLen then
            current = current .. " " .. word
        else
            table.insert(chunks, current)
            if #word <= maxLen then
                current = word
            else
                current = ""
                local pos = 1
                while pos <= #word do
                    local slice = word:sub(pos, pos + maxLen - 1)
                    if #slice == maxLen and (pos + maxLen) <= #word then
                        table.insert(chunks, slice)
                    else
                        current = slice
                    end
                    pos = pos + maxLen
                end
            end
        end
    end
    if #current > 0 then
        table.insert(chunks, current)
    end
    return chunks
end

local function recordModSent(bodyText)
    local now = os.clock()
    for i = #recentModSent, 1, -1 do
        if (now - recentModSent[i].time) > 12.0 then
            table.remove(recentModSent, i)
        end
    end
    local clean = trimStr(bodyText or ""):lower()
    if #clean > 0 then
        table.insert(recentModSent, { body = clean, time = now })
    end
end

local function isRecentModSent(bodyText)
    local now = os.clock()
    for i = #recentModSent, 1, -1 do
        if (now - recentModSent[i].time) > 12.0 then
            table.remove(recentModSent, i)
        end
    end
    local low = trimStr(bodyText or ""):lower()
    if #low == 0 then return false end
    for i, entry in ipairs(recentModSent) do
        if entry.body == low or (#low >= 6 and (entry.body:find(low, 1, true) or low:find(entry.body, 1, true))) then
            table.remove(recentModSent, i)
            return true
        end
    end
    return false
end

local function enqueueChatLine(text)
    if not text or #trimStr(text) == 0 then return end
    local prefix = getChatPrefix()
    local maxBodyLen = math.max(40, 92 - #prefix)
    local parts = splitMessage(text, maxBodyLen)
    for _, part in ipairs(parts) do
        local fullMsg = prefix .. part
        -- Safeguard: on normal chat (no prefix), prevent SA:MP from treating leading '/' as a command
        if prefix == "" and fullMsg:sub(1, 1) == "/" then
            fullMsg = " " .. fullMsg
        end
        if #chatQueue == 0 then
            uiAnim.chatQueueTotal = 0
        end
        table.insert(chatQueue, { send = fullMsg, body = trimStr(part) })
        uiAnim.chatQueueTotal = uiAnim.chatQueueTotal + 1
    end
end

local function enqueueChatLines(lines)
    for _, line in ipairs(lines) do
        enqueueChatLine(line)
    end
end

-- ============================================================================
-- SOUND, GUARDRAILS, AFK DETECTOR & NEARBY SCANNER
-- ============================================================================

local function playAlertSound(kind)
    if not soundAlerts[0] then return end
    if type(addOneOffSound) ~= "function" then return end
    local soundId = 1052
    if kind == "expired" then
        soundId = 1054
    elseif kind == "afk" then
        soundId = 1056
    end
    pcall(addOneOffSound, 0.0, 0.0, 0.0, soundId)
end

local function openWarnModal(title, message)
    warnModal.title = title
    warnModal.message = message
    warnModal.shouldOpen = true
end

local function checkPhaseGuardrail(code)
    if session.phase == "FINALIZAT" then
        openWarnModal("Test Finalizat", "Testul curent este deja finalizat (" .. session.verdict .. "). Apasa butonul Clear pentru a incepe un test nou.")
        return false
    end
    if session.phase == "TEORETIC" then
        if code == "0.5GO" or code == "1TmpTP" or code == "PrTP" or code == "PiTP" then
            openWarnModal("Faza Incorecta (Esti in TEORETIC)", "Nu poti folosi codul '" .. code .. "' in faza TEORETIC. Acesta este disponibil doar dupa trecerea la testul PRACTIC (PrTT).")
            return false
        end
        if code == "PrTT" and session.currentScore >= 3.0 then
            openWarnModal("Candidat Picat (3/3)", "Scorul este deja 3/3. Candidatul nu poate promova testul teoretic - foloseste PiTT.")
            return false
        end
    elseif session.phase == "PRACTIC" then
        if code == "1TmpTT" or code == "PrTT" or code == "PiTT" then
            openWarnModal("Faza Incorecta (Esti in PRACTIC)", "Nu poti folosi codul '" .. code .. "' in faza PRACTIC. Testul teoretic a fost deja finalizat.")
            return false
        end
        if code == "PrTP" and session.currentScore >= 3.0 then
            openWarnModal("Candidat Picat (3/3)", "Scorul este deja 3/3. Candidatul nu poate promova testul practic - foloseste PiTP.")
            return false
        end
    end
    return true
end

local function escapeLuaPattern(s)
    return (s:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"))
end

local function stripSampColors(s)
    return (s:gsub("{[0-9a-fA-F]+}", ""))
end

local function resolveCandidatePlayerId()
    if not isSampAvailable() then return nil end
    local cand = trimStr(ffi.string(candidateBuf))
    if #cand == 0 then return nil end
    local candLow = cand:lower()

    if candidateIdInt[0] >= 0 and sampIsPlayerConnected(candidateIdInt[0]) then
        local nick = sampGetPlayerNickname(candidateIdInt[0])
        if nick and nick:lower() == candLow then
            return candidateIdInt[0]
        end
    end

    for pid = 0, 999 do
        if sampIsPlayerConnected(pid) then
            local nick = sampGetPlayerNickname(pid)
            if nick and nick:lower() == candLow then
                candidateIdInt[0] = pid
                return pid
            end
        end
    end
    return nil
end

local function scanNearbyPlayers()
    nearbyModal.players = {}
    if not isSampAvailable() then return end
    local myX, myY, myZ = getCharCoordinates(PLAYER_PED)
    local allChars = getAllChars()
    for _, ped in ipairs(allChars) do
        if ped ~= PLAYER_PED and doesCharExist(ped) then
            local ok, pid = sampGetPlayerIdByCharHandle(ped)
            if ok and pid and sampIsPlayerConnected(pid) then
                local px, py, pz = getCharCoordinates(ped)
                local dist = math.sqrt((px - myX) ^ 2 + (py - myY) ^ 2 + (pz - myZ) ^ 2)
                if dist <= 25.0 then
                    local nick = sampGetPlayerNickname(pid)
                    if nick and #nick > 0 then
                        table.insert(nearbyModal.players, { id = pid, name = nick, dist = dist })
                    end
                end
            end
        end
    end
    table.sort(nearbyModal.players, function(a, b) return a.dist < b.dist end)
    nearbyModal.shouldOpen = true
end

-- ============================================================================
-- TIMER CONTROL
-- ============================================================================

local function startTimer(seconds, label)
    timerState.duration = seconds
    timerState.remaining = seconds
    timerState.running = true
    timerState.expired = false
    timerState.startedOnce = true
    timerState.warned10 = false
    timerState.timeoutPrompted = false
    timerState.lastTick = os.clock()
    timerState.modeLabel = label or (seconds == 60 and "60s TT" or "5m TP")
end

local function resetTimer(seconds, label)
    timerState.duration = seconds or timerState.duration
    timerState.remaining = timerState.duration
    timerState.running = false
    timerState.expired = false
    timerState.startedOnce = false
    timerState.warned10 = false
    timerState.timeoutPrompted = false
    timerState.lastTick = os.clock()
    if label then timerState.modeLabel = label end
end

local requestPenalty -- forward declaration
local pushToast      -- forward declaration

local function updateTimer()
    if not timerState.running then return end
    local now = os.clock()
    local dt = now - timerState.lastTick
    timerState.lastTick = now
    timerState.remaining = timerState.remaining - dt
    if timerState.remaining <= 10.0 and timerState.remaining > 0 and not timerState.warned10 then
        timerState.warned10 = true
        playAlertSound("warn10")
    end
    if timerState.remaining <= 0 then
        timerState.remaining = 0
        timerState.running = false
        timerState.expired = true
        playAlertSound("expired")
        if autoPromptTimeout[0] and not timerState.timeoutPrompted and (session.phase == "TEORETIC" or session.phase == "PRACTIC") then
            timerState.timeoutPrompted = true
            renderWindow[0] = true
            uiAnim.miniHud = false
            local timeoutCode = (session.phase == "TEORETIC") and "1TmpTT" or "1TmpTP"
            if requestPenalty then
                requestPenalty(timeoutCode)
            end
        end
    end
end

local function formatTimer(sec)
    local s = math.max(0, math.ceil(sec))
    local m = math.floor(s / 60)
    local r = s % 60
    return string.format("%02d:%02d", m, r)
end

-- ============================================================================
-- LOG GENERATION & FILE SAVING
-- ============================================================================

local function buildQuestionSectionLines(list, extraList, sectionTitle)
    local out = {}
    table.insert(out, sectionTitle)
    local anyAsked = false
    local combined = {}
    for _, item in ipairs(list) do table.insert(combined, item) end
    if extraList then
        for _, item in ipairs(extraList) do table.insert(combined, item) end
    end
    for _, item in ipairs(combined) do
        local rec = session.questions[item.id]
        if rec and rec.asked then
            anyAsked = true
            local prefixTag = (#rec.penalties > 0) and "[X]" or "[OK]"
            table.insert(out, string.format("  %s %s (%s)", prefixTag, item.id, rec.askedAt))
            table.insert(out, "      Intrebare: " .. item.q)
            if rec.candidateAnswers and #rec.candidateAnswers > 0 then
                table.insert(out, "      Conversatie chat:")
                for _, ans in ipairs(rec.candidateAnswers) do
                    local tag = (ans.role == "TESTER") and "[Tester]" or "[Candidat]"
                    table.insert(out, string.format("        > [%s] %s %s", ans.time, tag, ans.text))
                end
            end
            table.insert(out, "      Raspuns corect: " .. item.a)
            if #rec.penalties == 0 then
                table.insert(out, "      Status: Raspuns corect (fara depunctare)")
            else
                table.insert(out, "      Depunctat:")
                for _, p in ipairs(rec.penalties) do
                    table.insert(out, string.format("        - %s | Total dupa depunctare: %s (ora %s)",
                        getCodeDefinition(p.code), formatScore(p.totalAfter), p.time))
                end
            end
            if rec.afkEvents and #rec.afkEvents > 0 then
                for _, ae in ipairs(rec.afkEvents) do
                    table.insert(out, string.format("      Alerte AFK: %ds (ora %s)", ae.seconds, ae.time))
                end
            end
            table.insert(out, "")
        end
    end
    if not anyAsked then
        table.insert(out, "  (Nicio intrebare adresata)")
    end
    return out
end

local function buildLogText()
    local lines = {}
    local tScoreStr = session.teoreticScore ~= nil and formatScore(session.teoreticScore)
        or (session.phase == "TEORETIC" and formatScore(session.currentScore) or "N/A")
    local pScoreStr = session.practicScore ~= nil and formatScore(session.practicScore)
        or (session.phase == "PRACTIC" and formatScore(session.currentScore) or "N/A")

    table.insert(lines, "============================================================")
    table.insert(lines, "CRIMSON HELPER TESTLOG - RAPORT CANDIDAT")
    table.insert(lines, "============================================================")
    table.insert(lines, "Candidat:       " .. getCandidateName())
    table.insert(lines, "Tester:         " .. getTesterName())
    table.insert(lines, "Start test:     " .. session.startedAt)
    table.insert(lines, "Ultima salvare: " .. os.date("%Y-%m-%d %H:%M:%S"))
    table.insert(lines, "Faza curenta:   " .. session.phase)
    table.insert(lines, "Verdict:        " .. session.verdict)
    table.insert(lines, string.format("Alerte AFK:     %d incidente (total %ds)", #session.afkIncidents, session.totalAfkSeconds))
    table.insert(lines, "------------------------------------------------------------")
    table.insert(lines, string.format("Scor Teoretic:  %s (%s)", tScoreStr, session.teoreticStatus))
    table.insert(lines, string.format("Scor Practic:   %s (%s)", pScoreStr, session.practicStatus))
    table.insert(lines, "============================================================")
    table.insert(lines, "")

    for _, l in ipairs(buildQuestionSectionLines(QT_QUESTIONS, session.extraQT, "DETALII INTREBARI TEORETIC (QT):")) do
        table.insert(lines, l)
    end
    table.insert(lines, "")
    for _, l in ipairs(buildQuestionSectionLines(QP_QUESTIONS, session.extraQP, "DETALII INTREBARI PRACTIC (QP):")) do
        table.insert(lines, l)
    end
    table.insert(lines, "")
    table.insert(lines, "ISTORIC CRONOLOGIC COUNTER / ACTIUNI:")
    if #session.history == 0 then
        table.insert(lines, "  (Nicio actiune inregistrata)")
    else
        for _, h in ipairs(session.history) do
            table.insert(lines, "  " .. h)
        end
    end

    local notes = trimStr(ffi.string(notesBuf))
    if #notes > 0 then
        table.insert(lines, "")
        table.insert(lines, "NOTITE TESTER:")
        table.insert(lines, "  " .. notes)
    end
    table.insert(lines, "============================================================")
    return table.concat(lines, "\n")
end

local function buildShortSummary()
    local tScoreStr = session.teoreticScore ~= nil and formatScore(session.teoreticScore)
        or (session.phase == "TEORETIC" and formatScore(session.currentScore) or "N/A")
    local pScoreStr = session.practicScore ~= nil and formatScore(session.practicScore)
        or (session.phase == "PRACTIC" and formatScore(session.currentScore) or "N/A")
    return string.format(
        "Candidat: %s | Tester: %s | Teoretic: %s (%s) | Practic: %s (%s) | Verdict: %s",
        getCandidateName(), getTesterName(),
        tScoreStr, session.teoreticStatus,
        pScoreStr, session.practicStatus,
        session.verdict
    )
end

local function saveLogToFile()
    ensureDir(LOGS_DIR)
    local safeCand = sanitizeFilename(getCandidateName())
    local targetPath = string.format("%s\\%s_%s.txt", LOGS_DIR, session.fileStamp, safeCand)

    -- If candidate name was updated after an initial save as Necunoscut, remove old file
    if session.lastSavedPath and session.lastSavedPath ~= targetPath and doesFileExist(session.lastSavedPath) then
        if session.lastSavedPath:match("_Necunoscut%.txt$") then
            os.remove(session.lastSavedPath)
        end
    end

    local f = io.open(targetPath, "w")
    if f then
        f:write(buildLogText())
        f:close()
        session.lastSavedPath = targetPath
        session.lastSaveTime = os.date("%H:%M:%S")
        archiveState.needsRefresh = true
        return true
    end
    return false
end

-- ============================================================================
-- LOG ARCHIVE SCANNER & PARSER (PENTRU ADMINI)
-- ============================================================================

local function expandLegacyHistoryLine(line)
    local out = line
    out = out:gsub("%[PrTT%]", "Promovat testul teoretic:")
    out = out:gsub("%[PrTP%]", "Promovat testul practic:")
    out = out:gsub("%[PiTT%]", "Picat testul teoretic:")
    out = out:gsub("%[PiTP%]", "Picat testul practic:")
    out = out:gsub("%[FrT%]", "Fraudare test:")
    out = out:gsub("%] (0%.5GO) %->", function(c) return "] " .. getCodeDefinition(c) .. " ->" end)
    out = out:gsub("%] (1TmpTT) %->", function(c) return "] " .. getCodeDefinition(c) .. " ->" end)
    out = out:gsub("%] (1TmpTP) %->", function(c) return "] " .. getCodeDefinition(c) .. " ->" end)
    out = out:gsub("%] (0%.5) %->", function(c) return "] " .. getCodeDefinition(c) .. " ->" end)
    out = out:gsub("%] (1) %->", function(c) return "] " .. getCodeDefinition(c) .. " ->" end)
    out = out:gsub("%(Intrebare: ([%w_]+)%)", function(qid)
        local qInfo = QUESTION_BY_ID[qid]
        if qInfo then
            return "(Intrebare: " .. qInfo.q .. ")"
        end
        return "(Intrebare: " .. qid .. ")"
    end)
    return out
end

local function parseLogFile(filePath)
    local f = io.open(filePath, "r")
    if not f then return nil, "" end
    local raw = f:read("*a")
    f:close()

    local parsed = {
        candidat = "Necunoscut",
        tester = "Necunoscut",
        startTest = "-",
        lastSave = "-",
        phase = "-",
        verdict = "-",
        afkSummary = "0 incidente (total 0s)",
        scorTeoretic = "-",
        scorPractic = "-",
        teoretic = {},
        practic = {},
        history = {},
        notes = {}
    }

    local sec = "HEADER"
    local currentQ = nil

    for rawLine in (raw .. "\n"):gmatch("(.-)\r?\n") do
        local line = trimStr(rawLine)

        if line:match("^DETALII INTREBARI TEORETIC") then
            sec = "QT"
            currentQ = nil
        elseif line:match("^DETALII INTREBARI PRACTIC") then
            sec = "QP"
            currentQ = nil
        elseif line:match("^ISTORIC CRONOLOGIC") then
            sec = "HISTORY"
            currentQ = nil
        elseif line:match("^NOTITE TESTER:") then
            sec = "NOTES"
            currentQ = nil
        elseif sec == "HEADER" then
            local v
            v = line:match("^Candidat:%s*(.+)$")       if v then parsed.candidat = v end
            v = line:match("^Tester:%s*(.+)$")         if v then parsed.tester = v end
            v = line:match("^Start test:%s*(.+)$")     if v then parsed.startTest = v end
            v = line:match("^Ultima salvare:%s*(.+)$") if v then parsed.lastSave = v end
            v = line:match("^Faza curenta:%s*(.+)$")   if v then parsed.phase = v end
            v = line:match("^Verdict:%s*(.+)$")        if v then parsed.verdict = v end
            v = line:match("^Alerte AFK:%s*(.+)$")     if v then parsed.afkSummary = v end
            v = line:match("^Scor Teoretic:%s*(.+)$")  if v then parsed.scorTeoretic = v end
            v = line:match("^Scor Practic:%s*(.+)$")   if v then parsed.scorPractic = v end
        elseif sec == "QT" or sec == "QP" then
            local tag, qid, qtime, rest
            if line:match("^%[OK%]%s+") then
                tag = "OK"
                qid, qtime, rest = line:match("^%[OK%]%s+(%S+)%s*%(([^%)]*)%)(.*)$")
            elseif line:match("^%[X%]%s+") then
                tag = "X"
                qid, qtime, rest = line:match("^%[X%]%s+(%S+)%s*%(([^%)]*)%)(.*)$")
            end
            if tag and qid then
                local qInfo = QUESTION_BY_ID[qid]
                currentQ = {
                    id = qid,
                    status = tag,
                    time = qtime,
                    question = qInfo and qInfo.q or ("Intrebare extra (" .. qid .. ")"),
                    answer = qInfo and qInfo.a or "(Intrebare extra adresata de tester)",
                    candidateAnswers = {},
                    penalties = {},
                    afkEvents = {}
                }
                local legacyDep = rest and rest:match("^%s*%-%s*Depunctat:%s*(.+)$")
                if legacyDep then
                    for seg in (legacyDep .. "|"):gmatch("(.-)|") do
                        local s = trimStr(seg)
                        if #s > 0 then
                            local code, meta = s:match("^(%S+)%s*%(([^%)]+)%)$")
                            if code then
                                table.insert(currentQ.penalties, getCodeDefinition(code) .. " | " .. meta)
                            else
                                table.insert(currentQ.penalties, s)
                            end
                        end
                    end
                end
                if sec == "QT" then
                    table.insert(parsed.teoretic, currentQ)
                else
                    table.insert(parsed.practic, currentQ)
                end
            elseif currentQ then
                local qVal = line:match("^Intrebare:%s*(.+)$")
                local aVal = line:match("^Raspuns corect:%s*(.+)$")
                local cVal = line:match("^>%s*(.+)$")
                local afkVal = line:match("^Alerte AFK:%s*(.+)$")
                local pVal = line:match("^%-%s*(.+)$")
                if qVal then
                    currentQ.question = qVal
                elseif aVal then
                    currentQ.answer = aVal
                elseif cVal then
                    table.insert(currentQ.candidateAnswers, cVal)
                elseif afkVal then
                    table.insert(currentQ.afkEvents, afkVal)
                elseif pVal then
                    currentQ.status = "X"
                    table.insert(currentQ.penalties, pVal)
                end
            end
        elseif sec == "HISTORY" then
            if #line > 0 and not line:match("^=+$") and line ~= "(Nicio actiune inregistrata)" then
                table.insert(parsed.history, expandLegacyHistoryLine(line))
            end
        elseif sec == "NOTES" then
            if #line > 0 and not line:match("^=+$") then
                table.insert(parsed.notes, line)
            end
        end
    end

    return parsed, raw
end

local function buildReadableReportFromParsed(p)
    if not p then return "" end
    local out = {}
    table.insert(out, "============================================================")
    table.insert(out, "CRIMSON HELPER TESTLOG - RAPORT COMPLET (ADMIN VIEW)")
    table.insert(out, "============================================================")
    table.insert(out, "Candidat:       " .. p.candidat)
    table.insert(out, "Tester:         " .. p.tester)
    table.insert(out, "Start test:     " .. p.startTest)
    table.insert(out, "Ultima salvare: " .. p.lastSave)
    table.insert(out, "Verdict:        " .. p.verdict)
    table.insert(out, "Alerte AFK:     " .. (p.afkSummary or "0 incidente"))
    table.insert(out, "Scor Teoretic:  " .. p.scorTeoretic)
    table.insert(out, "Scor Practic:   " .. p.scorPractic)
    table.insert(out, "")

    local function appendQList(title, list)
        table.insert(out, title)
        if #list == 0 then
            table.insert(out, "  (Nicio intrebare inregistrata)")
        else
            for idx, q in ipairs(list) do
                local st = (q.status == "X") and "[DEPUNCTAT]" or "[CORECT]"
                table.insert(out, string.format("  %s #%d (ora %s)", st, idx, q.time))
                table.insert(out, "    Intrebare: " .. q.question)
                if q.candidateAnswers and #q.candidateAnswers > 0 then
                    table.insert(out, "    Conversatie chat:")
                    for _, ca in ipairs(q.candidateAnswers) do
                        table.insert(out, "      > " .. ca)
                    end
                end
                table.insert(out, "    Raspuns corect: " .. q.answer)
                if q.status == "X" and #q.penalties > 0 then
                    for _, pen in ipairs(q.penalties) do
                        table.insert(out, "    Depunctare: " .. pen)
                    end
                else
                    table.insert(out, "    Status: Raspuns corect (fara depunctare)")
                end
                if q.afkEvents and #q.afkEvents > 0 then
                    for _, ae in ipairs(q.afkEvents) do
                        table.insert(out, "    Alerte AFK: " .. ae)
                    end
                end
                table.insert(out, "")
            end
        end
    end

    appendQList("TEST TEORETIC:", p.teoretic)
    appendQList("TEST PRACTIC:", p.practic)
    table.insert(out, "ISTORIC CRONOLOGIC:")
    for _, h in ipairs(p.history) do
        table.insert(out, "  " .. h)
    end
    if #p.notes > 0 then
        table.insert(out, "")
        table.insert(out, "NOTITE TESTER:")
        for _, n in ipairs(p.notes) do
            table.insert(out, "  " .. n)
        end
    end
    return table.concat(out, "\n")
end

local function selectArchiveFile(idx)
    if idx < 1 or idx > #archiveState.files then
        archiveState.selectedIdx = 0
        archiveState.selectedFile = nil
        archiveState.parsed = nil
        archiveState.rawText = ""
        return
    end
    archiveState.selectedIdx = idx
    local fname = archiveState.files[idx]
    archiveState.selectedFile = fname
    local parsed, raw = parseLogFile(LOGS_DIR .. "\\" .. fname)
    archiveState.parsed = parsed
    archiveState.rawText = raw or ""
end

local function scanArchiveFolder()
    ensureDir(LOGS_DIR)
    local prevFile = archiveState.selectedFile
    local files = {}

    if type(findFirstFile) == "function" and type(findNextFile) == "function" and type(findClose) == "function" then
        local handle, fname = findFirstFile(LOGS_DIR .. "\\*.txt")
        if handle then
            while fname do
                if fname ~= "." and fname ~= ".." then
                    table.insert(files, fname)
                end
                fname = findNextFile(handle)
            end
            findClose(handle)
        end
    else
        local okLfs, lfs = pcall(require, "lfs")
        if okLfs and lfs then
            for fname in lfs.dir(LOGS_DIR) do
                if fname:match("%.txt$") then
                    table.insert(files, fname)
                end
            end
        end
    end

    table.sort(files, function(a, b) return a > b end)
    archiveState.files = files

    local newIdx = 0
    if prevFile then
        for i, f in ipairs(files) do
            if f == prevFile then
                newIdx = i
                break
            end
        end
    end
    if newIdx == 0 and #files > 0 then
        newIdx = 1
    end
    selectArchiveFile(newIdx)
end

-- ============================================================================
-- DISCORD WEBHOOK (ASYNC EFFIL + WININET)
-- ============================================================================

local function sendDiscordWebhookAsync(webhookUrl, payloadJson, attachFilename, attachContent)
    local url = trimStr(webhookUrl or "")
    if #url == 0 then
        webhookStatus.text = "Eroare: Webhook URL este gol."
        webhookStatus.isError = true
        return
    end
    local host, path = url:match("^https://([^/]+)(/api/webhooks/.+)$")
    if not host or not path then
        webhookStatus.text = "Eroare: URL invalid (trebuie https://discord.com/api/webhooks/...)."
        webhookStatus.isError = true
        return
    end
    if not okEffil or not effil then
        webhookStatus.text = "Eroare: Biblioteca effil nu este disponibila."
        webhookStatus.isError = true
        return
    end
    if webhookStatus.busy then
        webhookStatus.text = "Trimitere deja in curs..."
        webhookStatus.isError = false
        return
    end

    local boundary = "----HelperTestLogBoundary7MA4YWxkTrZu0gW"
    local parts = {}
    table.insert(parts, "--" .. boundary .. "\r\n")
    table.insert(parts, 'Content-Disposition: form-data; name="payload_json"\r\n')
    table.insert(parts, "Content-Type: application/json\r\n\r\n")
    table.insert(parts, payloadJson .. "\r\n")

    if attachFilename and attachContent and #attachContent > 0 then
        table.insert(parts, "--" .. boundary .. "\r\n")
        table.insert(parts, string.format('Content-Disposition: form-data; name="files[0]"; filename="%s"\r\n', attachFilename))
        table.insert(parts, "Content-Type: text/plain; charset=utf-8\r\n\r\n")
        table.insert(parts, attachContent .. "\r\n")
    end
    table.insert(parts, "--" .. boundary .. "--\r\n")

    local body = table.concat(parts)
    local contentType = "Content-Type: multipart/form-data; boundary=" .. boundary

    webhookStatus.busy = true
    webhookStatus.isError = false
    webhookStatus.text = "Se trimite pe Discord..."

    local runner = effil.thread(function(h, p, ct, payloadBody)
        local ffiLocal = require("ffi")
        ffiLocal.cdef[[
            typedef void* HINTERNET;
            typedef int BOOL;
            typedef unsigned long DWORD;
            HINTERNET InternetOpenA(const char* lpszAgent, DWORD dwAccessType, const char* lpszProxy, const char* lpszProxyBypass, DWORD dwFlags);
            HINTERNET InternetConnectA(HINTERNET hInternet, const char* lpszServerName, unsigned short nServerPort, const char* lpszUserName, const char* lpszPassword, DWORD dwService, DWORD dwFlags, DWORD dwContext);
            HINTERNET HttpOpenRequestA(HINTERNET hConnect, const char* lpszVerb, const char* lpszObjectName, const char* lpszVersion, const char* lpszReferrer, const char** lplpszAcceptTypes, DWORD dwFlags, DWORD dwContext);
            BOOL HttpSendRequestA(HINTERNET hRequest, const char* lpszHeaders, DWORD dwHeadersLength, const char* lpOptional, DWORD dwOptionalLength);
            BOOL HttpQueryInfoA(HINTERNET hRequest, DWORD dwInfoLevel, void* lpBuffer, DWORD* lpdwBufferLength, DWORD* lpdwIndex);
            BOOL InternetCloseHandle(HINTERNET hInternet);
        ]]
        local wininet = ffiLocal.load("wininet")
        local hNet = wininet.InternetOpenA("HelperTestLog/1.0", 1, nil, nil, 0)
        if hNet == nil then return false, 0, "InternetOpenA a esuat" end
        local hConn = wininet.InternetConnectA(hNet, h, 443, nil, nil, 3, 0, 0)
        if hConn == nil then
            wininet.InternetCloseHandle(hNet)
            return false, 0, "InternetConnectA a esuat"
        end
        -- INTERNET_FLAG_SECURE (0x00800000) | INTERNET_FLAG_RELOAD (0x80000000) | INTERNET_FLAG_NO_CACHE_WRITE (0x04000000)
        local flags = tonumber(0x84800000)
        local hReq = wininet.HttpOpenRequestA(hConn, "POST", p, nil, nil, nil, flags, 0)
        if hReq == nil then
            wininet.InternetCloseHandle(hConn)
            wininet.InternetCloseHandle(hNet)
            return false, 0, "HttpOpenRequestA a esuat"
        end
        local sent = wininet.HttpSendRequestA(hReq, ct, #ct, payloadBody, #payloadBody)
        local statusCode = 0
        if sent ~= 0 then
            local buf = ffiLocal.new("DWORD[1]")
            local sz = ffiLocal.new("DWORD[1]", 4)
            -- HTTP_QUERY_STATUS_CODE (19) | HTTP_QUERY_FLAG_NUMBER (0x20000000)
            if wininet.HttpQueryInfoA(hReq, 0x20000013, buf, sz, nil) ~= 0 then
                statusCode = tonumber(buf[0])
            end
        end
        wininet.InternetCloseHandle(hReq)
        wininet.InternetCloseHandle(hConn)
        wininet.InternetCloseHandle(hNet)
        if sent == 0 then
            return false, 0, "HttpSendRequestA a esuat"
        end
        return (statusCode >= 200 and statusCode < 300), statusCode, (statusCode >= 200 and statusCode < 300) and "OK" or ("HTTP " .. tostring(statusCode))
    end)

    webhookStatus.thread = runner(host, path, contentType, body)
end

local function truncateForDiscord(s, limit)
    if #s <= limit then return s end
    return s:sub(1, limit - 3) .. "..."
end

local function buildDiscordEmbedPayload(info)
    local vLow = (info.verdict or ""):lower()
    local color = 3447003
    if vLow:find("promovat", 1, true) then
        color = 3066993
    elseif vLow:find("fraud", 1, true) then
        color = 10181046
    elseif vLow:find("picat", 1, true) then
        color = 15158332
    end

    local payload = {
        username = "CRIMSON Helper TestLog",
        embeds = {
            {
                title = info.title or ("Raport Test Helper: " .. info.candidat),
                color = color,
                fields = {
                    { name = "Candidat", value = info.candidat, inline = true },
                    { name = "Tester", value = info.tester, inline = true },
                    { name = "Verdict", value = info.verdict, inline = true },
                    { name = "Scor Teoretic", value = info.scorTeoretic, inline = true },
                    { name = "Scor Practic", value = info.scorPractic, inline = true },
                    { name = "Alerte AFK", value = info.afkSummary, inline = true },
                    { name = "Rezumat Depunctari", value = truncateForDiscord(info.penaltiesSummary, 1020), inline = false }
                },
                footer = { text = "CRIMSON Helper TestLog | " .. os.date("%Y-%m-%d %H:%M:%S") }
            }
        }
    }
    return json.encode(payload)
end

local function sendSessionToDiscord(isTest)
    local url = trimStr(ffi.string(webhookUrlBuf))
    if isTest then
        local payload = buildDiscordEmbedPayload({
            title = "Test Conexiune Webhook - CRIMSON Helper TestLog",
            candidat = "Test",
            tester = getTesterName(),
            verdict = "Conexiune OK",
            scorTeoretic = "0/3",
            scorPractic = "0/3",
            afkSummary = "0 incidente",
            penaltiesSummary = "Acesta este un mesaj de test din modul HelperTestLog."
        })
        sendDiscordWebhookAsync(url, payload, nil, nil)
        return
    end

    saveLogToFile()
    local tScoreStr = session.teoreticScore ~= nil and formatScore(session.teoreticScore)
        or (session.phase == "TEORETIC" and formatScore(session.currentScore) or "N/A")
    local pScoreStr = session.practicScore ~= nil and formatScore(session.practicScore)
        or (session.phase == "PRACTIC" and formatScore(session.currentScore) or "N/A")

    local penLines = {}
    for _, list in ipairs({ QT_QUESTIONS, session.extraQT, QP_QUESTIONS, session.extraQP }) do
        for _, item in ipairs(list) do
            local rec = session.questions[item.id]
            if rec and rec.asked and #rec.penalties > 0 then
                local defs = {}
                for _, p in ipairs(rec.penalties) do
                    table.insert(defs, getCodeDefinition(p.code))
                end
                table.insert(penLines, string.format("- **%s**: %s", item.q, table.concat(defs, "; ")))
            end
        end
    end
    local penSummary = (#penLines > 0) and table.concat(penLines, "\n") or "Fara depunctari inregistrate."
    local fname = string.format("%s_%s.txt", session.fileStamp, sanitizeFilename(getCandidateName()))
    local payload = buildDiscordEmbedPayload({
        candidat = getCandidateName(),
        tester = getTesterName(),
        verdict = session.verdict,
        scorTeoretic = string.format("%s (%s)", tScoreStr, session.teoreticStatus),
        scorPractic = string.format("%s (%s)", pScoreStr, session.practicStatus),
        afkSummary = string.format("%d incidente (%ds)", #session.afkIncidents, session.totalAfkSeconds),
        penaltiesSummary = penSummary
    })
    sendDiscordWebhookAsync(url, payload, fname, buildLogText())
end

local function sendParsedToDiscord(p, fname, rawText)
    if not p then return end
    local url = trimStr(ffi.string(webhookUrlBuf))
    local penLines = {}
    for _, list in ipairs({ p.teoretic, p.practic }) do
        for _, q in ipairs(list) do
            if q.status == "X" and #q.penalties > 0 then
                table.insert(penLines, string.format("- **%s**: %s", q.question, table.concat(q.penalties, "; ")))
            end
        end
    end
    local penSummary = (#penLines > 0) and table.concat(penLines, "\n") or "Fara depunctari inregistrate."
    local payload = buildDiscordEmbedPayload({
        candidat = p.candidat,
        tester = p.tester,
        verdict = p.verdict,
        scorTeoretic = p.scorTeoretic,
        scorPractic = p.scorPractic,
        afkSummary = p.afkSummary or "0 incidente",
        penaltiesSummary = penSummary
    })
    sendDiscordWebhookAsync(url, payload, fname, rawText)
end

-- ============================================================================
-- AFK TRACKING & CHAT CAPTURE (SAMP.EVENTS)
-- ============================================================================

local function finalizeAfkIfActive()
    if not afkState.isAfk then return end
    local dur = math.floor((os.clock() - afkState.startedAt) + 0.5)
    if dur >= 3 then
        session.totalAfkSeconds = session.totalAfkSeconds + dur
        local nowTime = os.date("%H:%M:%S")
        local qId = afkState.activeQuestionId
        local qText = "Fara intrebare activa"
        if qId then
            local rec = session.questions[qId]
            if rec then
                rec.afkEvents = rec.afkEvents or {}
                table.insert(rec.afkEvents, { seconds = dur, time = nowTime })
            end
            local qInfo = QUESTION_BY_ID[qId]
            if qInfo then qText = qInfo.q end
        end
        table.insert(session.afkIncidents, { seconds = dur, time = nowTime, question = qText })
        table.insert(session.history, string.format(
            "[%s] [ALERTA AFK] Candidatul a stat AFK %d secunde (Intrebare: %s)",
            nowTime, dur, qText
        ))
        saveLogToFile()
    end
    afkState.isAfk = false
    afkState.duration = 0
    afkState.alertedSound = false
    afkState.activeQuestionId = nil
end

local function updateAfkDetector()
    if session.phase == "FINALIZAT" then
        if afkState.isAfk then finalizeAfkIfActive() end
        return
    end
    local pid = resolveCandidatePlayerId()
    if pid and sampIsPlayerPaused(pid) then
        if not afkState.isAfk then
            afkState.isAfk = true
            afkState.startedAt = os.clock()
            afkState.duration = 0
            afkState.alertedSound = false
            afkState.activeQuestionId = session.activeQuestion and session.activeQuestion.id or nil
        else
            afkState.duration = os.clock() - afkState.startedAt
            if afkState.duration >= 3.0 and not afkState.alertedSound then
                afkState.alertedSound = true
                playAlertSound("afk")
            end
        end
    elseif afkState.isAfk then
        finalizeAfkIfActive()
    end
end

function sampev.onServerMessage(color, text)
    if not autoCaptureChat[0] then return end
    if session.phase == "FINALIZAT" or not session.activeQuestion then return end
    local cand = trimStr(ffi.string(candidateBuf))
    local tester = trimStr(getTesterName())
    if #cand == 0 and #tester == 0 then return end

    local clean = trimStr(stripSampColors(text))
    clean = clean:gsub("^%[%d%d:%d%d:%d%d%]%s*", "")

    local captured = nil
    local role = nil
    local sender = nil
    local speaker, body = clean:match("^([^:]+):%s*(.+)$")
    if speaker and body then
        local spClean = trimStr(speaker)
        while true do
            local nextClean = spClean:gsub("^%[.-%]%s*", ""):gsub("^%(.-%)%s*", "")
            if nextClean == spClean then break end
            spClean = trimStr(nextClean)
        end
        if #cand > 0 and (spClean:lower() == cand:lower() or spClean:match("^" .. escapeLuaPattern(cand) .. "$")) then
            captured = trimStr(body)
            role = "CANDIDAT"
            sender = cand
        elseif #tester > 0 and spClean:lower() == tester:lower() then
            captured = trimStr(body)
            role = "TESTER"
            sender = tester
        end
    end

    if captured and #captured > 0 and role then
        if isRecentModSent(captured) then return end
        local qId = session.activeQuestion.id
        local rec = session.questions[qId]
        if rec then
            rec.candidateAnswers = rec.candidateAnswers or {}
            table.insert(rec.candidateAnswers, { text = captured, time = os.date("%H:%M:%S"), role = role, sender = sender })
            if role == "CANDIDAT" then
                uiAnim.captureFlash = 1.0
            end
            saveLogToFile()
        end
    end
end

-- ============================================================================
-- QUESTION, PENALTY, TRANSITION & CLEAR ACTIONS
-- ============================================================================

local function getFocusList(sectionCode)
    local base = (sectionCode == "QP") and QP_QUESTIONS or QT_QUESTIONS
    local extra = (sectionCode == "QP") and session.extraQP or session.extraQT
    local out = {}
    for _, item in ipairs(base) do table.insert(out, item) end
    for _, item in ipairs(extra) do table.insert(out, item) end
    return out
end

local function getFocusIndex(sectionCode, listLen)
    local idx = (sectionCode == "QP") and uiAnim.selectedIdxQP or uiAnim.selectedIdxQT
    if idx < 1 then idx = 1 end
    if idx > listLen then idx = listLen end
    return idx
end

local function setFocusIndex(sectionCode, idx, listLen)
    if idx < 1 then idx = 1 end
    if idx > listLen then idx = listLen end
    local prev = (sectionCode == "QP") and uiAnim.selectedIdxQP or uiAnim.selectedIdxQT
    if sectionCode == "QP" then
        uiAnim.selectedIdxQP = idx
    else
        uiAnim.selectedIdxQT = idx
    end
    if prev ~= idx then
        uiAnim.showRefText = autoShowRef[0]
    end
end

local function markQuestionAsked(item, section)
    if not session.questions[item.id] then
        session.questions[item.id] = {
            id = item.id,
            section = section,
            asked = true,
            markedCorrect = false,
            askedAt = os.date("%H:%M:%S"),
            penalties = {},
            candidateAnswers = {},
            afkEvents = {}
        }
    else
        session.questions[item.id].asked = true
    end
end

local function askQuestion(item, section)
    enqueueChatLine(item.q)
    if section == "QT" or section == "QP" then
        markQuestionAsked(item, section)
        session.activeQuestion = {
            id = item.id, rid = item.rid, section = section, q = item.q, a = item.a
        }
        if autoShowRef[0] then
            session.refQuestion = session.activeQuestion
            uiAnim.showRefText = true
        end
        if autoTimer[0] then
            if section == "QT" then
                startTimer(60, "60s TT")
            else
                startTimer(300, "5m TP")
            end
        end
        saveLogToFile()
    end
end

local function askExtraQuestion(sectionCode)
    local txt = trimStr(ffi.string(extraQuestionBuf))
    if #txt == 0 then return end
    local list = (sectionCode == "QT") and session.extraQT or session.extraQP
    local newId = string.format("%s_EXTRA_%d", sectionCode, #list + 1)
    local item = {
        id = newId,
        rid = "EXTRA",
        section = sectionCode,
        q = txt,
        a = "(Intrebare extra adresata de tester)",
        isExtra = true
    }
    table.insert(list, item)
    QUESTION_BY_ID[newId] = { id = newId, rid = "EXTRA", section = sectionCode, q = txt, a = item.a }
    imgui.StrCopy(extraQuestionBuf, "")
    askQuestion(item, sectionCode)
end

local function sendAnswerToChat(item)
    if item and item.a then
        enqueueChatLine(item.a)
    end
end

local function openConfirmModal(title, description, detailLines, color, onConfirm)
    confirmModal.title = title
    confirmModal.description = description
    confirmModal.detailLines = detailLines or {}
    confirmModal.color = color or imgui.ImVec4(0.85, 0.25, 0.25, 1.0)
    confirmModal.onConfirm = onConfirm
    confirmModal.shouldOpen = true
end

requestPenalty = function(penKey)
    if not checkPhaseGuardrail(penKey) then return end
    local p = REFERENCE_CODES.penalties[penKey]
    if not p then return end

    local targetQ = session.activeQuestion
    if not targetQ and (activeTab == "QT" or activeTab == "QP") then
        local fl = getFocusList(activeTab)
        local fi = fl[getFocusIndex(activeTab, #fl)]
        if fi then
            targetQ = { id = fi.id, rid = fi.rid, section = activeTab, q = fi.q, a = fi.a }
        end
    end

    local before = session.currentScore
    local after = roundHalf(math.min(3.0, before + p.delta))
    local msg = replaceScorePlaceholder(p.template, after)
    local qLabel = targetQ and targetQ.id or "Nicio intrebare activa!"
    local willAutoFail = (after >= 3.0)
    local autoFailCode = (session.phase == "TEORETIC") and "PiTT" or "PiTP"

    local details = {
        "Faza curenta: " .. session.phase,
        "Intrebare asociata: " .. qLabel,
        string.format("Counter: %s -> %s", formatScore(before), formatScore(after)),
        "Mesaj chat: " .. msg
    }
    if p.autoSendAnswer and autoSendCorrect[0] and targetQ and targetQ.a then
        table.insert(details, "Auto-raspuns corect: " .. targetQ.a)
    end
    if willAutoFail then
        table.insert(details, "LIMITA 3/3 ATINSA -> Se va aplica automat " .. autoFailCode .. " (PICAT)!")
        table.insert(details, "Mesaj auto-picare: " .. REFERENCE_CODES.transitions[autoFailCode].lines[1])
    end

    openConfirmModal(
        "Confirmare Depunctare: " .. p.code,
        "Esti sigur ca vrei sa aplici depunctarea " .. p.code .. "?",
        details,
        willAutoFail and imgui.ImVec4(0.92, 0.20, 0.20, 1.0) or imgui.ImVec4(0.95, 0.55, 0.15, 1.0),
        function()
            session.currentScore = after
            local nowTime = os.date("%H:%M:%S")
            local qId = targetQ and targetQ.id or nil
            if qId then
                local rec = session.questions[qId]
                if not rec then
                    rec = {
                        id = qId,
                        section = targetQ.section,
                        asked = true,
                        markedCorrect = false,
                        askedAt = nowTime,
                        penalties = {},
                        candidateAnswers = {},
                        afkEvents = {}
                    }
                    session.questions[qId] = rec
                else
                    rec.asked = true
                    rec.markedCorrect = false
                end
                table.insert(rec.penalties, {
                    code = p.code,
                    delta = p.delta,
                    totalAfter = after,
                    time = nowTime
                })
            end

            local qText = targetQ and targetQ.q or "Nicio intrebare activa"
            table.insert(session.history, string.format(
                "[%s] [%s] %s | Counter: %s -> %s | Intrebare: %s",
                nowTime, session.phase, getCodeDefinition(p.code), formatScore(before), formatScore(after), qText
            ))

            enqueueChatLine(msg)
            if p.autoSendAnswer and autoSendCorrect[0] and targetQ and targetQ.a then
                enqueueChatLine(targetQ.a)
            end

            timerState.running = false
            session.activeQuestion = nil

            if willAutoFail then
                finalizeAfkIfActive()
                if autoFailCode == "PiTT" then
                    session.teoreticScore = 3.0
                    session.teoreticStatus = "PICAT"
                    session.practicStatus = "Neefectuat"
                    session.verdict = "PICAT TEORETIC"
                else
                    session.practicScore = 3.0
                    session.practicStatus = "PICAT"
                    session.verdict = "PICAT PRACTIC"
                end
                session.phase = "FINALIZAT"
                table.insert(session.history, string.format(
                    "[%s] %s cu 3/3 (automat la atingerea limitei 3/3)",
                    nowTime,
                    (autoFailCode == "PiTT") and "Picat testul teoretic" or "Picat testul practic"
                ))
                enqueueChatLines(REFERENCE_CODES.transitions[autoFailCode].lines)
                saveLogToFile()
                if autoSendDiscord[0] and #trimStr(ffi.string(webhookUrlBuf)) > 0 then
                    sendSessionToDiscord(false)
                end
            else
                local sec = (targetQ and (targetQ.section == "QT" or targetQ.section == "QP")) and targetQ.section
                    or ((activeTab == "QT" or activeTab == "QP") and activeTab or nil)
                if sec then
                    local list = getFocusList(sec)
                    local baseIdx = getFocusIndex(sec, #list)
                    if targetQ then
                        for i, it in ipairs(list) do
                            if it.id == targetQ.id then baseIdx = i; break end
                        end
                    end
                    if baseIdx < #list then
                        setFocusIndex(sec, baseIdx + 1, #list)
                        if pushToast then
                            pushToast(p.code .. " aplicat -> Urmatoarea (" .. list[baseIdx + 1].id .. ")", "warn")
                        end
                    elseif pushToast then
                        pushToast(p.code .. " aplicat (ultima intrebare)", "warn")
                    end
                end
                saveLogToFile()
            end
        end
    )
end

local function requestTransition(trKey)
    if not checkPhaseGuardrail(trKey) then return end
    local tr = REFERENCE_CODES.transitions[trKey]
    if not tr then return end

    local previewLines = {}
    for _, line in ipairs(tr.lines) do
        table.insert(previewLines, replaceScorePlaceholder(line, session.currentScore))
    end

    local details = {}
    if trKey == "PrTT" then
        table.insert(details, "Salveaza Teoretic: " .. formatScore(session.currentScore) .. " (PROMOVAT)")
        table.insert(details, "Reseteaza Counter la 0/3 si trece in faza PRACTIC")
    elseif trKey == "PrTP" then
        table.insert(details, "Salveaza Practic: " .. formatScore(session.currentScore) .. " (PROMOVAT)")
        table.insert(details, "Finalizeaza testul si salveaza log-ul")
    elseif trKey == "PiTT" then
        table.insert(details, "Marcheaza Teoretic: 3/3 (PICAT)")
    elseif trKey == "PiTP" then
        table.insert(details, "Marcheaza Practic: 3/3 (PICAT)")
    elseif trKey == "FrT" then
        table.insert(details, "Anuleaza testul pentru FRAUDARE (3/3, 180 zile interdictie)")
    end
    for _, pl in ipairs(previewLines) do
        table.insert(details, "Chat: " .. pl)
    end

    local col = (trKey == "PrTT" or trKey == "PrTP")
        and imgui.ImVec4(0.20, 0.75, 0.35, 1.0)
        or imgui.ImVec4(0.90, 0.22, 0.22, 1.0)

    openConfirmModal(
        "Confirmare Cod: " .. tr.label,
        "Confirmi trimiterea si aplicarea codului " .. tr.code .. "?",
        details,
        col,
        function()
            local nowTime = os.date("%H:%M:%S")
            local function resolveFailQuestion()
                if session.activeQuestion then return session.activeQuestion end
                if activeTab == "QT" or activeTab == "QP" then
                    local fl = getFocusList(activeTab)
                    local fi = fl[getFocusIndex(activeTab, #fl)]
                    if fi then
                        local r = session.questions[fi.id]
                        if r and r.asked and #r.penalties == 0 and not r.markedCorrect then
                            return { id = fi.id, rid = fi.rid, section = activeTab, q = fi.q, a = fi.a }
                        end
                    end
                end
                return nil
            end

            if trKey == "PrTT" then
                local saved = session.currentScore
                session.teoreticScore = saved
                session.teoreticStatus = "PROMOVAT"
                session.practicStatus = "In curs"
                session.phase = "PRACTIC"
                session.currentScore = 0.0
                session.activeQuestion = nil
                activeTab = "QP"
                uiAnim.selectedIdxQP = 1
                uiAnim.phaseBanner = {
                    active = true,
                    text = "TEORETIC PROMOVAT (" .. formatScore(saved) .. ")",
                    sub = "Counter resetat la 0/3  ->  Trecere la Testul Practic",
                    untilTime = os.clock() + 3.0
                }
                resetTimer(300, "5m TP")
                table.insert(session.history, string.format(
                    "[%s] Promovat testul teoretic cu %s -> Counter resetat la 0/3, trecut la testul practic",
                    nowTime, formatScore(saved)
                ))
            elseif trKey == "PrTP" then
                finalizeAfkIfActive()
                local saved = session.currentScore
                session.practicScore = saved
                session.practicStatus = "PROMOVAT"
                session.verdict = "PROMOVAT"
                session.phase = "FINALIZAT"
                session.activeQuestion = nil
                timerState.running = false
                table.insert(session.history, string.format(
                    "[%s] Promovat testul practic cu %s -> Test PROMOVAT",
                    nowTime, formatScore(saved)
                ))
            elseif trKey == "PiTT" then
                finalizeAfkIfActive()
                local fq = resolveFailQuestion()
                if fq then
                    local rec = session.questions[fq.id]
                    if rec and #rec.penalties == 0 and not rec.markedCorrect then
                        rec.markedCorrect = false
                        table.insert(rec.penalties, {
                            code = "PiTT",
                            delta = roundHalf(math.max(0.0, 3.0 - session.currentScore)),
                            totalAfter = 3.0,
                            time = nowTime
                        })
                    end
                end
                session.currentScore = 3.0
                session.teoreticScore = 3.0
                session.teoreticStatus = "PICAT"
                session.practicStatus = "Neefectuat"
                session.verdict = "PICAT TEORETIC"
                session.phase = "FINALIZAT"
                session.activeQuestion = nil
                timerState.running = false
                table.insert(session.history, string.format(
                    "[%s] Picat testul teoretic cu 3/3", nowTime
                ))
            elseif trKey == "PiTP" then
                finalizeAfkIfActive()
                local fq = resolveFailQuestion()
                if fq then
                    local rec = session.questions[fq.id]
                    if rec and #rec.penalties == 0 and not rec.markedCorrect then
                        rec.markedCorrect = false
                        table.insert(rec.penalties, {
                            code = "PiTP",
                            delta = roundHalf(math.max(0.0, 3.0 - session.currentScore)),
                            totalAfter = 3.0,
                            time = nowTime
                        })
                    end
                end
                session.currentScore = 3.0
                session.practicScore = 3.0
                session.practicStatus = "PICAT"
                session.verdict = "PICAT PRACTIC"
                session.phase = "FINALIZAT"
                session.activeQuestion = nil
                timerState.running = false
                table.insert(session.history, string.format(
                    "[%s] Picat testul practic cu 3/3", nowTime
                ))
            elseif trKey == "FrT" then
                finalizeAfkIfActive()
                local fq = resolveFailQuestion()
                if fq then
                    local rec = session.questions[fq.id]
                    if not rec then
                        rec = {
                            id = fq.id,
                            section = fq.section,
                            asked = true,
                            markedCorrect = false,
                            askedAt = nowTime,
                            penalties = {},
                            candidateAnswers = {},
                            afkEvents = {}
                        }
                        session.questions[fq.id] = rec
                    else
                        rec.asked = true
                        rec.markedCorrect = false
                    end
                    table.insert(rec.penalties, {
                        code = "FrT",
                        delta = 3.0,
                        totalAfter = 3.0,
                        time = nowTime
                    })
                end
                if session.phase == "TEORETIC" then
                    session.teoreticScore = 3.0
                    session.teoreticStatus = "FRAUDARE"
                    session.practicStatus = "Neefectuat"
                else
                    session.practicScore = 3.0
                    session.practicStatus = "FRAUDARE"
                end
                session.currentScore = 3.0
                session.verdict = "PICAT - FRAUDARE (180 zile interdictie)"
                session.phase = "FINALIZAT"
                session.activeQuestion = nil
                timerState.running = false
                table.insert(session.history, string.format(
                    "[%s] Test anulat pentru fraudare / tentativa de fraudare (3/3, interdictie 180 zile)%s",
                    nowTime,
                    fq and (" | Intrebare: " .. fq.q) or ""
                ))
            end

            enqueueChatLines(previewLines)
            saveLogToFile()
            if session.phase == "FINALIZAT" and autoSendDiscord[0] and #trimStr(ffi.string(webhookUrlBuf)) > 0 then
                sendSessionToDiscord(false)
            end
        end
    )
end

local function requestClearAll()
    openConfirmModal(
        "Confirmare Clear (Reset Total)",
        "Esti sigur ca vrei sa golesti toate datele sesiunii curente?",
        {
            "Se vor reseta: Candidatul, Counter-ul, Scorurile, Marcajele [X]/[OK], Referinta, Cronometrul si Coada de chat.",
            "Fisierele deja salvate in MoonLoader/HelperTestLogs NU vor fi sterse."
        },
        imgui.ImVec4(0.90, 0.20, 0.20, 1.0),
        function()
            imgui.StrCopy(candidateBuf, "")
            candidateIdInt[0] = 0
            imgui.StrCopy(notesBuf, "")
            imgui.StrCopy(extraQuestionBuf, "")
            chatQueue = {}
            recentModSent = {}
            uiAnim.chatQueueTotal = 0
            uiAnim.captureFlash = 0.0
            uiAnim.scoreArcAnim = 0.0
            uiAnim.timerArcAnim = 1.0
            uiAnim.toasts = {}
            afkState.isAfk = false
            afkState.duration = 0
            afkState.alertedSound = false
            afkState.activeQuestionId = nil
            uiAnim.selectedIdxQT = 1
            uiAnim.selectedIdxQP = 1
            uiAnim.phaseBanner.active = false
            rebuildQuestionIndex()
            session = createFreshSession()
            resetTimer(60, "60s TT")
            activeTab = "INTRO"
        end
    )
end

-- ============================================================================
-- MIMGUI STYLING, FONTS & CUSTOM DASHBOARD WIDGETS
-- ============================================================================

local function applyCrimsonStyle()
    local style = imgui.GetStyle()
    local colors = style.Colors
    style.WindowRounding = 10.0
    style.ChildRounding = 8.0
    style.FrameRounding = 6.0
    style.PopupRounding = 10.0
    style.ScrollbarRounding = 6.0
    style.GrabRounding = 6.0
    style.WindowBorderSize = 1.0
    style.ChildBorderSize = 1.0
    style.FrameBorderSize = 0.0
    style.WindowPadding = imgui.ImVec2(12, 10)
    style.FramePadding = imgui.ImVec2(9, 6)
    style.ItemSpacing = imgui.ImVec2(8, 7)

    colors[imgui.Col.Text]              = imgui.ImVec4(0.945, 0.961, 0.976, 1.00)
    colors[imgui.Col.TextDisabled]      = imgui.ImVec4(0.541, 0.580, 0.651, 1.00)
    colors[imgui.Col.WindowBg]          = imgui.ImVec4(0.043, 0.051, 0.071, 0.97)
    colors[imgui.Col.ChildBg]           = imgui.ImVec4(0.082, 0.098, 0.137, 0.96)
    colors[imgui.Col.PopupBg]           = imgui.ImVec4(0.070, 0.082, 0.114, 0.99)
    colors[imgui.Col.Border]            = imgui.ImVec4(0.149, 0.180, 0.251, 0.85)
    colors[imgui.Col.FrameBg]           = imgui.ImVec4(0.110, 0.133, 0.188, 1.00)
    colors[imgui.Col.FrameBgHovered]    = imgui.ImVec4(0.145, 0.176, 0.247, 1.00)
    colors[imgui.Col.FrameBgActive]     = imgui.ImVec4(0.180, 0.215, 0.300, 1.00)
    colors[imgui.Col.TitleBg]           = imgui.ImVec4(0.055, 0.065, 0.090, 1.00)
    colors[imgui.Col.TitleBgActive]     = imgui.ImVec4(0.550, 0.100, 0.180, 1.00)
    colors[imgui.Col.Button]            = imgui.ImVec4(0.137, 0.165, 0.231, 1.00)
    colors[imgui.Col.ButtonHovered]     = imgui.ImVec4(0.882, 0.114, 0.282, 1.00)
    colors[imgui.Col.ButtonActive]      = imgui.ImVec4(0.957, 0.247, 0.369, 1.00)
    colors[imgui.Col.Header]            = imgui.ImVec4(0.882, 0.114, 0.282, 0.32)
    colors[imgui.Col.HeaderHovered]     = imgui.ImVec4(0.882, 0.114, 0.282, 0.55)
    colors[imgui.Col.HeaderActive]      = imgui.ImVec4(0.882, 0.114, 0.282, 0.80)
    colors[imgui.Col.CheckMark]         = imgui.ImVec4(0.957, 0.247, 0.369, 1.00)
    colors[imgui.Col.PlotHistogram]     = imgui.ImVec4(0.882, 0.114, 0.282, 1.00)
    colors[imgui.Col.Separator]         = imgui.ImVec4(0.165, 0.200, 0.278, 0.70)
    colors[imgui.Col.ScrollbarBg]       = imgui.ImVec4(0.055, 0.065, 0.090, 0.50)
    colors[imgui.Col.ScrollbarGrab]     = imgui.ImVec4(0.200, 0.240, 0.330, 0.90)
    colors[imgui.Col.ScrollbarGrabHovered] = imgui.ImVec4(0.882, 0.114, 0.282, 0.85)
end

imgui.OnInitialize(function()
    local io = imgui.GetIO()
    io.IniFilename = nil
    applyCrimsonStyle()

    local fontDir = getWorkingDirectory() .. "\\resource\\fonts\\"
    local medPath = fontDir .. "Montserrat-Medium.ttf"
    local semiPath = fontDir .. "Montserrat-SemiBold.ttf"
    local boldPath = fontDir .. "Montserrat-Bold.ttf"
    local faPath = fontDir .. "fa-solid-900.ttf"

    local winReg = "C:\\Windows\\Fonts\\segoeui.ttf"
    local winBold = "C:\\Windows\\Fonts\\segoeuib.ttf"

    local regFile = doesFileExist(medPath) and medPath or (doesFileExist(winReg) and winReg or nil)
    local semiFile = doesFileExist(semiPath) and semiPath or regFile
    local boldFile = doesFileExist(boldPath) and boldPath or (doesFileExist(winBold) and winBold or regFile)
    local hasFa = doesFileExist(faPath) and (faRanges ~= nil)

    local atlas = io.Fonts
    local defRanges = atlas:GetGlyphRangesDefault()

    local function loadMergedFont(ttfPath, sizePx, faSizePx)
        if not ttfPath then return nil end
        local f = atlas:AddFontFromFileTTF(ttfPath, sizePx, nil, defRanges)
        if hasFa then
            local cfg = imgui.ImFontConfig()
            cfg.MergeMode = true
            cfg.PixelSnapH = true
            cfg.GlyphMinAdvanceX = faSizePx + 1.0
            atlas:AddFontFromFileTTF(faPath, faSizePx, cfg, faRanges)
        end
        return f
    end

    fonts.regular  = loadMergedFont(regFile,  15.0, 13.0)
    fonts.semibold = loadMergedFont(semiFile, 15.0, 13.0)
    fonts.bold     = loadMergedFont(boldFile, 16.0, 13.5)
    if boldFile then
        fonts.title = atlas:AddFontFromFileTTF(boldFile, 19.0, nil, defRanges)
    end
    fonts.big = loadMergedFont(boldFile, 28.0, 24.0)
    if fonts.regular then
        io.FontDefault = fonts.regular
    end
end)

local function coloredButton(label, size, r, g, b)
    imgui.PushStyleColor(imgui.Col.Button, imgui.ImVec4(r, g, b, 1.0))
    imgui.PushStyleColor(imgui.Col.ButtonHovered, imgui.ImVec4(math.min(1, r + 0.12), math.min(1, g + 0.12), math.min(1, b + 0.12), 1.0))
    imgui.PushStyleColor(imgui.Col.ButtonActive, imgui.ImVec4(math.min(1, r + 0.20), math.min(1, g + 0.20), math.min(1, b + 0.20), 1.0))
    local clicked = imgui.Button(label, size or imgui.ImVec2(0, 0))
    imgui.PopStyleColor(3)
    return clicked
end

local function lerp(a, b, t)
    return a + (b - a) * math.max(0.0, math.min(1.0, t))
end

local function expEase(cur, target, speed, dt)
    local t = 1.0 - math.exp(-(speed or 12.0) * math.max(0.001, dt or 0.016))
    local val = cur + (target - cur) * t
    if math.abs(target - val) < 0.002 then return target end
    return val
end

local function smoothstep(t)
    local c = math.max(0.0, math.min(1.0, t))
    return c * c * (3.0 - 2.0 * c)
end

pushToast = function(msg, tone)
    table.insert(uiAnim.toasts, {
        text = msg,
        tone = tone or "info",
        bornAt = os.clock(),
        duration = 2.6
    })
    if #uiAnim.toasts > 3 then
        table.remove(uiAnim.toasts, 1)
    end
end

local function modernToggle(label, boolPtr, dt)
    local p = imgui.GetCursorScreenPos()
    local dl = imgui.GetWindowDrawList()
    local w, h = 34, 18
    local radius = 6.5

    local clicked = imgui.InvisibleButton("##tgl_" .. label, imgui.ImVec2(w, h))
    if clicked then
        boolPtr[0] = not boolPtr[0]
    end
    local hov = imgui.IsItemHovered()
    local on = boolPtr[0]
    local target = on and 1.0 or 0.0
    local anim = uiAnim.toggleAnims[label]
    if anim == nil then anim = target end
    anim = expEase(anim, target, 14.0, dt or 0.016)
    uiAnim.toggleAnims[label] = anim

    local bgCol
    if on then
        bgCol = hov and imgui.U32(0.95, 0.24, 0.37, 1.0) or imgui.U32(0.88, 0.11, 0.28, 1.0)
    else
        bgCol = hov and imgui.U32(0.22, 0.26, 0.36, 1.0) or imgui.U32(0.15, 0.18, 0.26, 1.0)
    end
    dl:AddRectFilled(p, imgui.ImVec2(p.x + w, p.y + h), bgCol, h * 0.5)
    local minX = p.x + h * 0.5
    local maxX = p.x + w - h * 0.5
    local knobX = minX + (maxX - minX) * anim
    local knobY = p.y + h * 0.5
    dl:AddCircleFilled(imgui.ImVec2(knobX, knobY), radius, imgui.U32(0.98, 0.98, 0.99, 1.0), 16)

    imgui.SameLine(0, 8)
    imgui.SetCursorPosY(imgui.GetCursorPosY() + 1)
    imgui.TextColored(on and imgui.ImVec4(0.94, 0.96, 0.98, 1.0) or imgui.ImVec4(0.68, 0.72, 0.80, 1.0), label)
    return clicked
end

local function drawPillBadge(text, bgR, bgG, bgB, txtR, txtG, txtB)
    local p = imgui.GetCursorScreenPos()
    local dl = imgui.GetWindowDrawList()
    local ts = imgui.CalcTextSize(text)
    local padX, padY = 9, 4
    local w, h = ts.x + padX * 2, ts.y + padY * 2
    dl:AddRectFilled(p, imgui.ImVec2(p.x + w, p.y + h), imgui.U32(bgR, bgG, bgB, 1.0), h * 0.5)
    dl:AddText(imgui.ImVec2(p.x + padX, p.y + padY), imgui.U32(txtR, txtG, txtB, 1.0), text)
    imgui.Dummy(imgui.ImVec2(w, h))
end

local function drawSubtleCardGradient(r, g, b, alphaTop, heightRatio)
    local wp = imgui.GetWindowPos()
    local ws = imgui.GetWindowSize()
    local dl = imgui.GetWindowDrawList()
    local h = math.max(12.0, ws.y * (heightRatio or 0.35))
    dl:PushClipRect(imgui.ImVec2(wp.x + 1, wp.y + 1), imgui.ImVec2(wp.x + ws.x - 1, wp.y + ws.y - 1), true)
    dl:AddRectFilled(
        imgui.ImVec2(wp.x + 1, wp.y + 1),
        imgui.ImVec2(wp.x + ws.x - 1, wp.y + h),
        imgui.U32(r, g, b, alphaTop or 0.055),
        7.0
    )
    dl:PopClipRect()
end

local function drawRadialRing(center, radius, thickness, fraction, r, g, b)
    local dl = imgui.GetWindowDrawList()
    dl:AddCircleFilled(center, radius - thickness * 0.4, imgui.U32(0.045, 0.055, 0.085, 0.90), 40)
    dl:AddCircle(center, radius, imgui.U32(0.20, 0.25, 0.36, 1.0), 48, thickness)
    local frac = math.max(0.0, math.min(1.0, fraction or 0.0))
    if frac > 0.005 then
        local aMin = -math.pi * 0.5
        local aMax = aMin + math.pi * 2.0 * frac
        dl:PathClear()
        dl:PathArcTo(center, radius, aMin, aMax, 48)
        dl:PathStroke(imgui.U32(r, g, b, 0.18), false, thickness + 4.0)
        dl:PathClear()
        dl:PathArcTo(center, radius, aMin, aMax, 48)
        dl:PathStroke(imgui.U32(r, g, b, 1.0), false, thickness)
    end
end

local function drawMenuItem(id, iconName, label, isSelected, dt)
    local p = imgui.GetCursorScreenPos()
    local dl = imgui.GetWindowDrawList()
    local w = imgui.GetContentRegionAvail().x
    local h = 36

    local clicked = imgui.InvisibleButton("##menu_" .. id, imgui.ImVec2(w, h))
    local hov = imgui.IsItemHovered()
    local hovAnim = expEase(uiAnim.railHover[id] or 0.0, hov and 1.0 or 0.0, 14.0, dt)
    uiAnim.railHover[id] = hovAnim

    if isSelected then
        dl:AddRectFilled(p, imgui.ImVec2(p.x + w, p.y + h), imgui.U32(0.88, 0.11, 0.28, 0.24), 8.0)
        dl:AddRectFilled(
            imgui.ImVec2(p.x, p.y + 4),
            imgui.ImVec2(p.x + 3.5, p.y + h - 4),
            imgui.U32(0.98, 0.32, 0.45, 1.0),
            1.5
        )
    elseif hovAnim > 0.01 then
        dl:AddRectFilled(p, imgui.ImVec2(p.x + w, p.y + h), imgui.U32(0.16, 0.20, 0.30, 0.65 * hovAnim), 8.0)
    end

    local iconStr = ic(iconName)
    local txtCol = isSelected and imgui.U32(0.98, 0.98, 1.0, 1.0) or (hov and imgui.U32(0.94, 0.96, 0.99, 1.0) or imgui.U32(0.70, 0.75, 0.84, 1.0))
    local iconCol = isSelected and imgui.U32(0.98, 0.32, 0.45, 1.0) or txtCol

    pushFont(fonts.semibold)
    local ts = imgui.CalcTextSize(label)
    local isz = imgui.CalcTextSize(iconStr)
    if #iconStr > 0 then
        dl:AddText(imgui.ImVec2(p.x + 12, p.y + (h - isz.y) * 0.5), iconCol, iconStr)
    end
    dl:AddText(imgui.ImVec2(p.x + 38, p.y + (h - ts.y) * 0.5), txtCol, label)
    popFont(fonts.semibold)
    return clicked
end

local function markCorrectAndNext(sectionCode)
    local list = getFocusList(sectionCode)
    local idx = getFocusIndex(sectionCode, #list)
    local item = list[idx]
    if not item then return end
    markQuestionAsked(item, sectionCode)
    if session.questions[item.id] then
        session.questions[item.id].markedCorrect = true
    end
    session.activeQuestion = nil
    timerState.running = false
    if idx < #list then
        setFocusIndex(sectionCode, idx + 1, #list)
        pushToast(item.id .. " marcat [OK] -> Urmatoarea", "ok")
    else
        pushToast(item.id .. " marcat [OK] (ultima intrebare)", "ok")
    end
    saveLogToFile()
end

local function drawSplashScreen()
    local elapsed = os.clock() - uiAnim.splashStart
    local fadeOutWindow = 0.40
    local loadDur = math.max(0.2, uiAnim.splashDuration - fadeOutWindow)
    local rawProg = math.min(1.0, math.max(0.0, elapsed / loadDur))
    local prog = 1.0 - math.pow(1.0 - rawProg, 3.0)
    local rem = uiAnim.splashDuration - elapsed
    local fadeAlpha = (rem < fadeOutWindow) and math.max(0.0, rem / fadeOutWindow) or 1.0
    local openAlpha = math.min(1.0, uiAnim.currentAlpha / 0.90)
    local a = fadeAlpha * openAlpha

    local wp = imgui.GetWindowPos()
    local ws = imgui.GetWindowSize()
    local dl = imgui.GetWindowDrawList()

    dl:PushClipRect(wp, imgui.ImVec2(wp.x + ws.x, wp.y + ws.y), false)
    dl:AddRectFilled(wp, imgui.ImVec2(wp.x + ws.x, wp.y + ws.y), imgui.U32(0.043, 0.051, 0.071, 0.98 * a), 10.0)
    dl:AddRectFilled(
        imgui.ImVec2(wp.x + 1, wp.y + 1),
        imgui.ImVec2(wp.x + ws.x - 1, wp.y + ws.y * 0.45),
        imgui.U32(0.75, 0.07, 0.24, 0.09 * a),
        10.0
    )

    local cx = wp.x + ws.x * 0.5
    local cy = wp.y + ws.y * 0.44
    local pulse = 0.5 + 0.5 * math.sin(elapsed * 5.0)
    dl:AddCircle(imgui.ImVec2(cx, cy), 34 + pulse * 5, imgui.U32(0.95, 0.22, 0.36, (0.30 - 0.14 * pulse) * a), 40, 2.0)
    dl:AddRectFilled(
        imgui.ImVec2(cx - 28, cy - 28), imgui.ImVec2(cx + 28, cy + 28),
        imgui.U32(0.86, 0.11, 0.27, a),
        14.0
    )

    pushFont(fonts.big)
    local shieldStr = ic("ICON_FA_SHIELD_ALT")
    local ssz = imgui.CalcTextSize(shieldStr)
    dl:AddText(imgui.ImVec2(cx - ssz.x * 0.5, cy - ssz.y * 0.5), imgui.U32(1, 1, 1, a), shieldStr)
    popFont(fonts.big)

    pushFont(fonts.title)
    local titleStr = "CRIMSON HELPER STUDIO"
    local tsz = imgui.CalcTextSize(titleStr)
    dl:AddText(imgui.ImVec2(cx - tsz.x * 0.5, cy + 44), imgui.U32(0.96, 0.97, 0.99, a), titleStr)
    popFont(fonts.title)

    local tester = getTesterName()
    local stStr = rawProg < 0.25 and "Initializare CRIMSON Studio..."
        or (rawProg < 0.55 and ("Detectare SA:MP (" .. tester .. ")...")
        or (rawProg < 0.82 and "Incarcare intrebari (HelperQuestions.json)..."
        or (rawProg < 0.96 and "Pregatire TestLog..."
        or ("Gata! Bun venit, " .. tester))))
    local stsz = imgui.CalcTextSize(stStr)
    dl:AddText(imgui.ImVec2(cx - stsz.x * 0.5, cy + 72), imgui.U32(0.60, 0.65, 0.74, a), stStr)

    local barW, barH = 240, 6
    local bx = cx - barW * 0.5
    local by = cy + 100
    dl:AddRectFilled(imgui.ImVec2(bx, by), imgui.ImVec2(bx + barW, by + barH), imgui.U32(0.12, 0.15, 0.22, a), 3.0)
    if prog > 0.02 then
        dl:AddRectFilled(
            imgui.ImVec2(bx, by), imgui.ImVec2(bx + barW * prog, by + barH),
            imgui.U32(0.92, 0.16, 0.34, a),
            3.0
        )
    end
    local subStr = "Tester: " .. tester .. "  |  CRIMSON SA:MP"
    local subsz = imgui.CalcTextSize(subStr)
    dl:AddText(imgui.ImVec2(cx - subsz.x * 0.5, cy + 118), imgui.U32(0.48, 0.56, 0.68, a), subStr)
    dl:PopClipRect()

    if elapsed >= uiAnim.splashDuration then
        uiAnim.splashActive = false
        uiAnim.studioFadeIn = 0.0
    end
end

local function drawHeaderBar()
    local wp = imgui.GetWindowPos()
    local ws = imgui.GetWindowSize()
    local dl = imgui.GetWindowDrawList()

    dl:AddRectFilledMultiColor(
        imgui.ImVec2(wp.x + 10, wp.y), imgui.ImVec2(wp.x + ws.x - 10, wp.y + 2.5),
        imgui.U32(0.75, 0.07, 0.24, 1.0), imgui.U32(0.99, 0.34, 0.48, 1.0),
        imgui.U32(0.99, 0.34, 0.48, 1.0), imgui.U32(0.75, 0.07, 0.24, 1.0)
    )

    local menuOpen = imgui.IsPopupOpen("##hamburger_drawer")
    local mr = menuOpen and 0.84 or 0.13
    local mg = menuOpen and 0.13 or 0.16
    local mb = menuOpen and 0.28 or 0.24
    if coloredButton(ic("ICON_FA_BARS") .. "##hdr_menu", imgui.ImVec2(32, 26), mr, mg, mb) then
        uiAnim.openMenuPopup = true
        uiAnim.menuAnim = 0.0
    end
    if imgui.IsItemHovered() then
        imgui.SetTooltip("Meniu (Tab-uri & Setari)")
    end
    imgui.SameLine(0, 8)

    drawPillBadge("CRIMSON", 0.88, 0.11, 0.28, 1.0, 1.0, 1.0)
    imgui.SameLine(0, 10)

    local tabNames = {
        INTRO = "Intro & Reguli",
        QC    = "Curiozitate",
        QT    = "Teorie",
        QP    = "Practic",
        LOG   = "Log & Arhiva"
    }
    imgui.AlignTextToFramePadding()
    pushFont(fonts.semibold)
    imgui.TextColored(imgui.ImVec4(0.95, 0.96, 0.98, 1.0), tabNames[activeTab] or "Studio")
    imgui.SameLine(0, 8)
    imgui.TextColored(imgui.ImVec4(0.56, 0.62, 0.72, 1.0), "|  Faza " .. session.phase)
    popFont(fonts.semibold)

    if #chatQueue > 0 then
        imgui.SameLine(0, 12)
        local sentSoFar = math.max(1, (uiAnim.chatQueueTotal - #chatQueue) + 1)
        drawPillBadge(string.format("Se trimite %d/%d", sentSoFar, math.max(sentSoFar, uiAnim.chatQueueTotal)), 0.45, 0.28, 0.08, 0.98, 0.84, 0.45)
        imgui.SameLine(0, 4)
        if coloredButton(ic("ICON_FA_STOP") .. "##hdr_stop_q", imgui.ImVec2(28, 24), 0.78, 0.14, 0.18) then
            chatQueue = {}
            recentModSent = {}
            uiAnim.chatQueueTotal = 0
        end
    end

    local candLabel = getCandidateName()
    if candidateIdInt[0] > 0 then
        candLabel = candLabel .. " #" .. candidateIdInt[0]
    end
    if afkState.isAfk then
        candLabel = candLabel .. string.format(" (AFK %ds!)", math.floor(afkState.duration + 0.5))
    end

    local candBtnW = math.min(230, math.max(135, imgui.CalcTextSize(candLabel).x + 28))
    local rightTotalW = candBtnW + 76
    imgui.SameLine(0, 8)
    local avail = imgui.GetContentRegionAvail().x
    if avail > rightTotalW then
        imgui.Dummy(imgui.ImVec2(avail - rightTotalW, 0))
        imgui.SameLine(0, 0)
    end
    local cr, cg, cb = 0.10, 0.13, 0.20
    if afkState.isAfk then cr, cg, cb = 0.72, 0.12, 0.16 end
    if coloredButton(ic("ICON_FA_USER") .. " " .. candLabel .. "##cand_pill", imgui.ImVec2(candBtnW, 26), cr, cg, cb) then
        candModal.shouldOpen = true
    end
    if imgui.IsItemHovered() then
        imgui.SetTooltip("Click pentru Candidat, Langa mine, Tester, Canal & Delay")
    end

    imgui.SameLine(0, 6)
    if coloredButton(ic("ICON_FA_COMPRESS") .. "##mini_btn", imgui.ImVec2(30, 26), 0.13, 0.16, 0.24) then
        uiAnim.miniHud = true
    end
    if imgui.IsItemHovered() then
        imgui.SetTooltip("Restrange in Mini-HUD flotant")
    end

    imgui.SameLine(0, 6)
    if coloredButton(ic("ICON_FA_TIMES") .. "##close_win", imgui.ImVec2(30, 26), 0.16, 0.18, 0.26) then
        renderWindow[0] = false
    end
end

local function drawHamburgerPopup(dt)
    local wp = imgui.GetWindowPos()
    if uiAnim.openMenuPopup then
        imgui.OpenPopup("##hamburger_drawer")
        uiAnim.openMenuPopup = false
    end

    if imgui.IsPopupOpen("##hamburger_drawer") then
        uiAnim.menuAnim = expEase(uiAnim.menuAnim, 1.0, 14.0, dt)
        local slideY = (1.0 - smoothstep(uiAnim.menuAnim)) * 10.0
        imgui.SetNextWindowPos(imgui.ImVec2(wp.x + 12, wp.y + 44 + slideY), imgui.Cond.Always)
        imgui.SetNextWindowSize(imgui.ImVec2(226, 0), imgui.Cond.Always)
    end

    imgui.PushStyleVarVec2(imgui.StyleVar.WindowPadding, imgui.ImVec2(8, 8))
    imgui.PushStyleVarVec2(imgui.StyleVar.ItemSpacing, imgui.ImVec2(0, 5))
    imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, math.max(0.05, uiAnim.currentAlpha * uiAnim.menuAnim))
    imgui.PushStyleColor(imgui.Col.PopupBg, imgui.ImVec4(0.055, 0.065, 0.095, 0.99))

    if imgui.BeginPopup("##hamburger_drawer", imgui.WindowFlags.NoMove + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
        imgui.TextColored(imgui.ImVec4(0.54, 0.59, 0.68, 1.0), "NAVIGARE")
        imgui.Separator()

        local navItems = {
            { id = "INTRO", icon = "ICON_FA_BOOK",            label = "Intro & Reguli" },
            { id = "QC",    icon = "ICON_FA_QUESTION_CIRCLE", label = "Curiozitate (QC)" },
            { id = "QT",    icon = "ICON_FA_GRADUATION_CAP",  label = "Teorie (QT)" },
            { id = "QP",    icon = "ICON_FA_TOOLS",           label = "Practic (QP)" },
            { id = "LOG",   icon = "ICON_FA_FOLDER_OPEN",     label = "Log & Arhiva" }
        }
        for _, it in ipairs(navItems) do
            if drawMenuItem(it.id, it.icon, it.label, activeTab == it.id, dt) then
                activeTab = it.id
                imgui.CloseCurrentPopup()
            end
        end

        imgui.Separator()
        if drawMenuItem("settings", "ICON_FA_COG", "Setari HUD", false, dt) then
            imgui.CloseCurrentPopup()
            settingsModal.shouldOpen = true
        end
        if drawMenuItem("clear", "ICON_FA_TRASH", "Clear Sesiune", false, dt) then
            imgui.CloseCurrentPopup()
            requestClearAll()
        end
        imgui.EndPopup()
    end

    imgui.PopStyleColor(1)
    imgui.PopStyleVar(3)
end

local function handleDelayedPreviewTooltip(key, title, lines)
    if imgui.IsItemHovered() then
        if uiAnim.hoverPreviewKey ~= key then
            uiAnim.hoverPreviewKey = key
            uiAnim.hoverPreviewSince = os.clock()
        end
        if (os.clock() - uiAnim.hoverPreviewSince) >= 5.0 then
            imgui.BeginTooltip()
            imgui.PushTextWrapPos(480.0)
            pushFont(fonts.semibold)
            imgui.TextColored(imgui.ImVec4(0.95, 0.35, 0.45, 1.0), title)
            popFont(fonts.semibold)
            imgui.Separator()
            for _, line in ipairs(lines) do
                imgui.TextWrapped(line)
            end
            imgui.PopTextWrapPos()
            imgui.EndTooltip()
        end
        return true
    end
    return false
end

local function drawIntroTab()
    pushFont(fonts.semibold)
    imgui.TextColored(imgui.ImVec4(0.95, 0.35, 0.45, 1.0), "INTRODUCERE & REGULAMENT TEST")
    popFont(fonts.semibold)
    imgui.TextColored(imgui.ImVec4(0.55, 0.60, 0.70, 1.0), "Apasa un buton pentru a trimite pe chat  |  Tine mouse-ul 5s pe buton pentru preview text")
    imgui.Separator()
    imgui.Spacing()

    local tester = getTesterName()
    local anyHov = false
    for _, sec in ipairs(INTRO_SECTIONS) do
        imgui.PushIDStr(sec.id)
        local resolved = {}
        for _, line in ipairs(sec.lines) do
            table.insert(resolved, (line:gsub("{TESTER}", tester)))
        end
        if coloredButton(ic("ICON_FA_PAPER_PLANE") .. "  " .. sec.label, imgui.ImVec2(-1, 42), 0.16, 0.21, 0.31) then
            enqueueChatLines(resolved)
            pushToast("Intro trimis pe chat", "ok")
        end
        if handleDelayedPreviewTooltip("intro_" .. sec.id, sec.label, resolved) then
            anyHov = true
        end
        imgui.Spacing()
        imgui.PopID()
    end
    if not anyHov then
        uiAnim.hoverPreviewKey = nil
    end
end

local function drawQCTab()
    pushFont(fonts.semibold)
    imgui.TextColored(imgui.ImVec4(0.95, 0.35, 0.45, 1.0), "CURIOZITATE (QC)")
    popFont(fonts.semibold)
    imgui.TextColored(imgui.ImVec4(0.55, 0.60, 0.70, 1.0), "Apasa un buton pentru a trimite pe chat  |  Tine mouse-ul 5s pe buton pentru preview text")
    imgui.Separator()
    imgui.Spacing()

    local anyHov = false
    if coloredButton(ic("ICON_FA_PAPER_PLANE") .. "  Trimite Intro QC##qc_intro", imgui.ImVec2(-1, 40), 0.15, 0.32, 0.25) then
        enqueueChatLine(QC_INTRO)
        pushToast("Intro QC trimis", "ok")
    end
    if handleDelayedPreviewTooltip("qc_intro", "Intro Curiozitate (QC)", { QC_INTRO }) then
        anyHov = true
    end
    imgui.Spacing()
    imgui.Separator()
    imgui.Spacing()

    for i, item in ipairs(QC_QUESTIONS) do
        imgui.PushIDStr(item.id)
        local btnLbl = ic("ICON_FA_PAPER_PLANE") .. "  " .. item.id .. "  -  " .. (item.label or ("Intrebare #" .. i))
        if coloredButton(btnLbl, imgui.ImVec2(-1, 40), 0.18, 0.23, 0.34) then
            enqueueChatLine(item.q)
            pushToast(item.id .. " trimisa", "ok")
        end
        if handleDelayedPreviewTooltip("qc_" .. item.id, item.id, { item.q }) then
            anyHov = true
        end
        imgui.Spacing()
        imgui.PopID()
    end
    if not anyHov then
        uiAnim.hoverPreviewKey = nil
    end
end

local function drawFocusStage(sectionCode, dt)
    local list = getFocusList(sectionCode)
    local curIdx = getFocusIndex(sectionCode, #list)
    local item = list[curIdx]
    local rec = item and session.questions[item.id] or nil

    if sectionCode == "QT" then
        -- Optional intro QT shortcut
        if coloredButton(ic("ICON_FA_PAPER_PLANE") .. " Trimite Intro Teorie##intro_qt_btn", imgui.ImVec2(-1, 26), 0.15, 0.30, 0.24) then
            enqueueChatLine(QT_INTRO)
            pushToast("Intro Teorie trimis", "ok")
        end
        imgui.Spacing()
    end

    -- 1. Slim Telemetry Strip (Score Ring | Question Picker | Timer Ring)
    imgui.PushStyleVarVec2(imgui.StyleVar.WindowPadding, imgui.ImVec2(14, 10))
    imgui.BeginChild("##telemetry_bar", imgui.ImVec2(-1, 72), true, imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoScrollWithMouse)
    drawSubtleCardGradient(0.88, 0.11, 0.28, 0.055, 0.55)
    local pBar = imgui.GetCursorScreenPos()
    local availW = imgui.GetContentRegionAvail().x

    -- Score Radial Ring (left)
    local scTarget = session.currentScore / 3.0
    uiAnim.scoreArcAnim = expEase(uiAnim.scoreArcAnim, scTarget, 10.0, dt)
    local scR, scG, scB = 0.22, 0.80, 0.48
    if session.currentScore >= 3.0 then scR, scG, scB = 0.94, 0.22, 0.26
    elseif session.currentScore >= 2.0 then scR, scG, scB = 0.96, 0.56, 0.16
    elseif session.currentScore > 0.0 then scR, scG, scB = 0.94, 0.72, 0.18 end

    drawRadialRing(imgui.ImVec2(pBar.x + 24, pBar.y + 26), 18, 4.0, uiAnim.scoreArcAnim, scR, scG, scB)
    imgui.Dummy(imgui.ImVec2(48, 52))
    imgui.SameLine(0, 8)
    imgui.BeginGroup()
    imgui.Dummy(imgui.ImVec2(0, 6))
    pushFont(fonts.bold)
    imgui.TextColored(imgui.ImVec4(scR, scG, scB, 1.0), formatScore(session.currentScore))
    popFont(fonts.bold)
    if afkState.isAfk then
        imgui.TextColored(imgui.ImVec4(1.0, 0.25, 0.25, 1.0), string.format("AFK %ds!", math.floor(afkState.duration + 0.5)))
    elseif session.teoreticScore ~= nil then
        imgui.TextColored(imgui.ImVec4(0.55, 0.85, 0.95, 1.0), "TT: " .. formatScore(session.teoreticScore))
    else
        imgui.TextColored(imgui.ImVec4(0.58, 0.62, 0.70, 1.0), "Scor curent")
    end
    imgui.EndGroup()

    -- Question Picker (true center)
    local pickerW = 220
    local pickX = math.max(165, math.floor((availW - pickerW) * 0.5))
    imgui.SameLine(pickX)
    imgui.BeginGroup()
    imgui.Dummy(imgui.ImVec2(0, 12))
    if coloredButton(ic("ICON_FA_CHEVRON_LEFT") .. "##prev_q", imgui.ImVec2(30, 28), 0.14, 0.18, 0.26) then
        setFocusIndex(sectionCode, curIdx - 1, #list)
    end
    imgui.SameLine(0, 5)
    local pickerLbl = string.format("%s (%d/%d) %s##qpicker_btn", item and item.id or "-", curIdx, #list, ic("ICON_FA_CHEVRON_DOWN"))
    if coloredButton(pickerLbl, imgui.ImVec2(150, 28), 0.16, 0.20, 0.30) then
        qPickerModal.shouldOpen = true
    end
    if imgui.IsItemHovered() then
        imgui.SetTooltip("Deschide lista completa de intrebari & + Intrebare Extra")
    end
    imgui.SameLine(0, 5)
    if coloredButton(ic("ICON_FA_CHEVRON_RIGHT") .. "##next_q", imgui.ImVec2(30, 28), 0.14, 0.18, 0.26) then
        setFocusIndex(sectionCode, curIdx + 1, #list)
    end
    imgui.EndGroup()

    -- Timer Ring (right)
    local tFrac = timerState.duration > 0 and (timerState.remaining / timerState.duration) or 0
    uiAnim.timerArcAnim = expEase(uiAnim.timerArcAnim, tFrac, 10.0, dt)
    local tmR, tmG, tmB = 0.22, 0.78, 0.48
    if timerState.expired or timerState.remaining <= 10 then tmR, tmG, tmB = 0.92, 0.22, 0.26
    elseif tFrac < 0.35 then tmR, tmG, tmB = 0.95, 0.58, 0.16 end

    imgui.SameLine(math.max(410, availW - 210))
    local pTm = imgui.GetCursorScreenPos()
    drawRadialRing(imgui.ImVec2(pTm.x + 22, pTm.y + 26), 18, 4.0, uiAnim.timerArcAnim, tmR, tmG, tmB)
    imgui.Dummy(imgui.ImVec2(46, 52))
    imgui.SameLine(0, 6)
    imgui.BeginGroup()
    imgui.Dummy(imgui.ImVec2(0, 6))
    pushFont(fonts.bold)
    imgui.TextColored(imgui.ImVec4(tmR, tmG, tmB, 1.0), formatTimer(timerState.remaining))
    popFont(fonts.bold)
    imgui.TextColored(imgui.ImVec4(0.58, 0.62, 0.70, 1.0), timerState.modeLabel)
    imgui.EndGroup()
    imgui.SameLine(0, 10)
    imgui.BeginGroup()
    imgui.Dummy(imgui.ImVec2(0, 12))
    local playIcon = timerState.running and (ic("ICON_FA_PAUSE") .. "##tm_pp") or (ic("ICON_FA_PLAY") .. "##tm_pp")
    if coloredButton(playIcon, imgui.ImVec2(30, 28), 0.18, 0.28, 0.42) then
        if timerState.running then
            timerState.running = false
        else
            if timerState.remaining <= 0 then
                timerState.remaining = timerState.duration
                timerState.expired = false
            end
            timerState.running = true
            timerState.startedOnce = true
            timerState.lastTick = os.clock()
        end
    end
    imgui.SameLine(0, 4)
    if coloredButton(ic("ICON_FA_REDO") .. "##tm_rst", imgui.ImVec2(30, 28), 0.16, 0.19, 0.26) then
        local defSec = (sectionCode == "QT") and 60 or 300
        resetTimer(defSec, (sectionCode == "QT") and "60s TT" or "5m TP")
    end
    imgui.EndGroup()
    imgui.EndChild()
    imgui.PopStyleVar(1)

    imgui.Spacing()

    -- 2. Airy Hero Question Card + Side-by-Side Comparison
    local availH = math.max(210, imgui.GetContentRegionAvail().y - 44)
    imgui.BeginChild("##hero_card", imgui.ImVec2(-1, availH), true, imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoScrollWithMouse)
    drawSubtleCardGradient(0.88, 0.11, 0.28, 0.055, 0.30)

    if item then
        drawPillBadge(item.id, 0.88, 0.11, 0.28, 1.0, 1.0, 1.0)
        imgui.SameLine(0, 8)
        if rec and #rec.penalties > 0 then
            local tags = {}
            for _, pen in ipairs(rec.penalties) do table.insert(tags, pen.code) end
            drawPillBadge("Depunctat: " .. table.concat(tags, ", "), 0.55, 0.14, 0.16, 1.0, 0.80, 0.82)
        elseif rec and rec.markedCorrect then
            drawPillBadge(ic("ICON_FA_CHECK") .. " Corect", 0.12, 0.40, 0.22, 0.65, 0.96, 0.74)
        elseif rec and rec.asked then
            drawPillBadge(ic("ICON_FA_CLOCK") .. " In curs", 0.12, 0.30, 0.44, 0.58, 0.88, 0.98)
        else
            drawPillBadge("Nepusa", 0.16, 0.19, 0.26, 0.65, 0.70, 0.78)
        end
        if item.hint then
            imgui.SameLine(0, 8)
            drawPillBadge(ic("ICON_FA_BOLT") .. " " .. item.hint, 0.48, 0.30, 0.08, 0.99, 0.84, 0.45)
        end

        local sendW = 148
        imgui.SameLine(0, 8)
        local aw = imgui.GetContentRegionAvail().x
        if aw > sendW then
            imgui.Dummy(imgui.ImVec2(aw - sendW, 0))
            imgui.SameLine(0, 0)
        end
        if coloredButton(ic("ICON_FA_PAPER_PLANE") .. " Trimite pe chat##hero_ask", imgui.ImVec2(sendW, 28), 0.84, 0.13, 0.28) then
            askQuestion(item, sectionCode)
            pushToast(item.id .. " trimisa pe chat", "ok")
        end

        imgui.Spacing()
        pushFont(fonts.bold)
        imgui.TextWrapped(item.q)
        popFont(fonts.bold)
        imgui.Spacing()
        imgui.Separator()
        imgui.Spacing()

        -- Side-by-Side Comparison
        local cmpH = math.max(100, imgui.GetContentRegionAvail().y - 2)
        local halfW = math.floor((imgui.GetContentRegionAvail().x - 10) * 0.5)

        -- Left: Captured Candidate Reply (with Cyan Flash Pulse on new reply!)
        local flash = uiAnim.captureFlash
        if flash > 0.01 then
            imgui.PushStyleColor(imgui.Col.Border, imgui.ImVec4(0.25, 0.82, 0.98, flash))
        end
        imgui.BeginChild("##cand_cmp", imgui.ImVec2(halfW, cmpH), true, imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoScrollWithMouse)
        if flash > 0.01 then
            imgui.PopStyleColor(1)
        end
        pushFont(fonts.semibold)
        imgui.TextColored(imgui.ImVec4(0.49, 0.83, 0.98, 1.0), "CONVERSATIE CHAT (CANDIDAT & TESTER)")
        popFont(fonts.semibold)
        imgui.Separator()
        imgui.BeginChild("##cand_txt_scroll", imgui.ImVec2(-1, -1), false)
        if rec and rec.candidateAnswers and #rec.candidateAnswers > 0 then
            for idx, ans in ipairs(rec.candidateAnswers) do
                imgui.PushIDInt(idx)
                if imgui.SmallButton("x") then
                    table.remove(rec.candidateAnswers, idx)
                    saveLogToFile()
                    imgui.PopID()
                    break
                end
                imgui.SameLine()
                if ans.role == "TESTER" then
                    imgui.TextColored(imgui.ImVec4(0.98, 0.76, 0.45, 1.0), string.format("[%s] [Tester]", ans.time))
                else
                    imgui.TextColored(imgui.ImVec4(0.49, 0.83, 0.98, 1.0), string.format("[%s] [Candidat]", ans.time))
                end
                imgui.SameLine()
                imgui.TextWrapped(ans.text)
                imgui.PopID()
            end
        else
            imgui.TextColored(imgui.ImVec4(0.45, 0.50, 0.58, 1.0), "Se asteapta mesajele din chat...")
        end
        imgui.EndChild()
        imgui.EndChild()

        imgui.SameLine(0, 10)

        -- Right: Reference Answer (GUI only + Send to Chat)
        imgui.BeginChild("##ref_cmp", imgui.ImVec2(0, cmpH), true, imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoScrollWithMouse)
        pushFont(fonts.semibold)
        imgui.AlignTextToFramePadding()
        imgui.TextColored(imgui.ImVec4(0.37, 0.92, 0.83, 1.0), "RASPUNS CORECT (" .. item.rid .. ")")
        popFont(fonts.semibold)
        imgui.SameLine(0, 8)
        local eyeAvail = imgui.GetContentRegionAvail().x
        if eyeAvail > 28 then
            imgui.Dummy(imgui.ImVec2(eyeAvail - 28, 0))
            imgui.SameLine(0, 0)
        end
        local eyeLbl = uiAnim.showRefText and (ic("ICON_FA_EYE_SLASH") .. "##eye_ref") or (ic("ICON_FA_EYE") .. "##eye_ref")
        if coloredButton(eyeLbl, imgui.ImVec2(28, 22), 0.14, 0.18, 0.25) then
            uiAnim.showRefText = not uiAnim.showRefText
        end
        imgui.Separator()
        local refBodyH = math.max(40, imgui.GetContentRegionAvail().y - 34)
        imgui.BeginChild("##ref_txt_scroll", imgui.ImVec2(-1, refBodyH), false)
        if uiAnim.showRefText then
            imgui.TextWrapped(item.a)
        else
            imgui.TextColored(imgui.ImVec4(0.45, 0.50, 0.58, 1.0), "(Ascuns - apasa ochiul pentru a afisa)")
        end
        imgui.EndChild()
        if coloredButton(ic("ICON_FA_COMMENT_DOTS") .. " Trimite raspuns pe chat##hero_ans", imgui.ImVec2(-1, 26), 0.44, 0.27, 0.11) then
            sendAnswerToChat(item)
            pushToast("Raspuns corect trimis", "info")
        end
        imgui.EndChild()
    end
    imgui.EndChild()

    -- 3. Context-Aware Minimal Action Bar (bottom)
    local isTT = (session.phase == "TEORETIC")
    local isTP = (session.phase == "PRACTIC")
    if coloredButton(ic("ICON_FA_CHECK") .. " Corect " .. ic("ICON_FA_ARROW_RIGHT") .. "##ok_next", imgui.ImVec2(138, 30), 0.14, 0.48, 0.28) then
        markCorrectAndNext(sectionCode)
    end
    imgui.SameLine(0, 6)
    if coloredButton("0.5 Partial##dock_05", imgui.ImVec2(92, 30), 0.62, 0.36, 0.10) then requestPenalty("0.5") end
    if isTP then
        imgui.SameLine(0, 6)
        if coloredButton("0.5 Gram.##dock_05go", imgui.ImVec2(86, 30), 0.62, 0.36, 0.10) then requestPenalty("0.5GO") end
    end
    imgui.SameLine(0, 6)
    if coloredButton("1 Incorect##dock_1", imgui.ImVec2(92, 30), 0.68, 0.16, 0.18) then requestPenalty("1") end
    imgui.SameLine(0, 6)
    local tmpCode = isTT and "1TmpTT" or "1TmpTP"
    local tmpLbl = isTT and "1 Timp 60s##dock_t" or "1 Timp 5m##dock_t"
    if coloredButton(tmpLbl, imgui.ImVec2(94, 30), 0.68, 0.16, 0.18) then requestPenalty(tmpCode) end

    local prCode = isTT and "PrTT" or "PrTP"
    local prLbl = isTT and "Promovat TT (PrTT)##dock_pr" or "Promovat TP (PrTP)##dock_pr"
    local prW = 165
    local rightW = prW + 40
    imgui.SameLine(0, 8)
    local remW = imgui.GetContentRegionAvail().x
    if remW > rightW then
        imgui.Dummy(imgui.ImVec2(remW - rightW, 0))
        imgui.SameLine(0, 0)
    end
    if coloredButton(prLbl, imgui.ImVec2(prW, 30), 0.16, 0.54, 0.28) then requestTransition(prCode) end
    imgui.SameLine(0, 6)
    if coloredButton(ic("ICON_FA_ELLIPSIS_H") .. "##dock_more", imgui.ImVec2(34, 30), 0.16, 0.20, 0.28) then
        moreCodesModal.shouldOpen = true
    end
end

local function drawMiniHudWindow(dt)
    imgui.SetNextWindowSize(imgui.ImVec2(0, 0), imgui.Cond.Always)
    local flags = imgui.WindowFlags.NoTitleBar + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize
    if imgui.Begin("CRIMSON Mini-HUD##mini_win", renderWindow, flags) then
        local wp = imgui.GetWindowPos()
        local ws = imgui.GetWindowSize()
        local dl = imgui.GetWindowDrawList()
        dl:AddRectFilledMultiColor(
            imgui.ImVec2(wp.x + 10, wp.y), imgui.ImVec2(wp.x + ws.x - 10, wp.y + 2.5),
            imgui.U32(0.75, 0.07, 0.24, 1.0), imgui.U32(0.99, 0.34, 0.48, 1.0),
            imgui.U32(0.99, 0.34, 0.48, 1.0), imgui.U32(0.75, 0.07, 0.24, 1.0)
        )

        local menuOpen = imgui.IsPopupOpen("##hamburger_drawer")
    local mr = menuOpen and 0.84 or 0.13
    local mg = menuOpen and 0.13 or 0.16
    local mb = menuOpen and 0.28 or 0.24
    if coloredButton(ic("ICON_FA_BARS") .. "##hdr_menu", imgui.ImVec2(32, 26), mr, mg, mb) then
        uiAnim.openMenuPopup = true
        uiAnim.menuAnim = 0.0
    end
    if imgui.IsItemHovered() then
        imgui.SetTooltip("Meniu (Tab-uri & Setari)")
    end
    imgui.SameLine(0, 8)

    drawPillBadge("CRIMSON", 0.88, 0.11, 0.28, 1.0, 1.0, 1.0)
        imgui.SameLine(0, 10)

        -- Mini Score Ring
        local pSc = imgui.GetCursorScreenPos()
        local scR, scG, scB = 0.22, 0.80, 0.48
        if session.currentScore >= 3.0 then scR, scG, scB = 0.94, 0.22, 0.26
        elseif session.currentScore >= 2.0 then scR, scG, scB = 0.96, 0.56, 0.16
        elseif session.currentScore > 0.0 then scR, scG, scB = 0.94, 0.72, 0.18 end
        drawRadialRing(imgui.ImVec2(pSc.x + 14, pSc.y + 14), 10.5, 2.5, session.currentScore / 3.0, scR, scG, scB)
        imgui.Dummy(imgui.ImVec2(28, 28))
        imgui.SameLine(0, 4)
        pushFont(fonts.bold)
        imgui.TextColored(imgui.ImVec4(scR, scG, scB, 1.0), formatScore(session.currentScore))
        popFont(fonts.bold)

        imgui.SameLine(0, 10)
        -- Mini Timer Ring
        local pTm = imgui.GetCursorScreenPos()
        local tFrac = timerState.duration > 0 and (timerState.remaining / timerState.duration) or 0
        local tmR, tmG, tmB = 0.22, 0.78, 0.48
        if timerState.expired or timerState.remaining <= 10 then tmR, tmG, tmB = 0.92, 0.22, 0.26
        elseif tFrac < 0.35 then tmR, tmG, tmB = 0.95, 0.58, 0.16 end
        drawRadialRing(imgui.ImVec2(pTm.x + 14, pTm.y + 14), 10.5, 2.5, tFrac, tmR, tmG, tmB)
        imgui.Dummy(imgui.ImVec2(28, 28))
        imgui.SameLine(0, 4)
        pushFont(fonts.bold)
        imgui.TextColored(imgui.ImVec4(tmR, tmG, tmB, 1.0), formatTimer(timerState.remaining))
        popFont(fonts.bold)

        if session.activeQuestion then
            imgui.SameLine(0, 8)
            drawPillBadge(session.activeQuestion.id, 0.16, 0.20, 0.30, 0.90, 0.94, 0.98)
        end
        if afkState.isAfk then
            imgui.SameLine(0, 8)
            drawPillBadge(string.format("AFK %ds!", math.floor(afkState.duration + 0.5)), 0.78, 0.12, 0.16, 1.0, 1.0, 1.0)
        end

        imgui.SameLine(0, 10)
        if coloredButton(ic("ICON_FA_EXPAND") .. " Extinde##mini_exp", imgui.ImVec2(88, 24), 0.84, 0.13, 0.28) then
            uiAnim.miniHud = false
        end
    end
    imgui.End()
end

local function drawLogTab()
    imgui.TextColored(imgui.ImVec4(0.95, 0.35, 0.42, 1.0), "REZULTATE & LOG SESIUNE")
    imgui.Separator()
    imgui.Spacing()

    if coloredButton("Salveaza Log Acum##save_log", imgui.ImVec2(150, 28), 0.20, 0.52, 0.30) then
        saveLogToFile()
    end
    imgui.SameLine()
    if coloredButton("Copy Rezumat##copy_sum", imgui.ImVec2(130, 28), 0.24, 0.34, 0.54) then
        setClipboardText(buildShortSummary())
    end
    imgui.SameLine()
    if coloredButton("Trimite pe Discord##send_dc", imgui.ImVec2(155, 28), 0.34, 0.39, 0.75) then
        sendSessionToDiscord(false)
    end
    imgui.SameLine()
    if session.lastSaveTime then
        imgui.TextColored(imgui.ImVec4(0.40, 0.85, 0.50, 1.0), "Salvat la " .. session.lastSaveTime)
    else
        imgui.TextColored(imgui.ImVec4(0.65, 0.65, 0.70, 1.0), "Nesalvat inca")
    end

    if session.lastSavedPath then
        imgui.TextColored(imgui.ImVec4(0.65, 0.65, 0.70, 1.0), "Fisier: " .. session.lastSavedPath)
    end

    imgui.Spacing()
    imgui.Text("Discord Webhook URL:")
    imgui.SameLine()
    local whFlags = showWebhookUrl[0] and 0 or imgui.InputTextFlags.Password
    imgui.SetNextItemWidth(math.max(120, imgui.GetContentRegionAvail().x - 190))
    if imgui.InputText("##webhook_url", webhookUrlBuf, 256, whFlags) then
        saveSettings()
    end
    imgui.SameLine()
    imgui.Checkbox("Arata##wh_show", showWebhookUrl)
    imgui.SameLine()
    if imgui.Button("Test##wh_test", imgui.ImVec2(55, 0)) then
        sendSessionToDiscord(true)
    end

    if imgui.Checkbox("Auto-trimite pe Discord la finalizare (PrTP / PiTT / PiTP / FrT)", autoSendDiscord) then
        saveSettings()
    end
    if #webhookStatus.text > 0 then
        local wCol = webhookStatus.isError and imgui.ImVec4(0.95, 0.30, 0.30, 1.0) or imgui.ImVec4(0.45, 0.88, 0.55, 1.0)
        imgui.TextColored(wCol, "Discord: " .. webhookStatus.text)
    end

    imgui.Spacing()
    imgui.Text("Notite tester:")
    imgui.InputTextMultiline("##notes", notesBuf, 512, imgui.ImVec2(-1, 50))

    imgui.Spacing()
    imgui.Text("Previzualizare Log:")
    imgui.BeginChild("##log_preview", imgui.ImVec2(-1, math.max(110, imgui.GetContentRegionAvail().y)), true)
    imgui.TextWrapped(buildLogText())
    imgui.EndChild()
end

local function drawArchiveQuestionList(title, qList)
    imgui.TextColored(imgui.ImVec4(0.95, 0.35, 0.42, 1.0), title)
    imgui.Separator()
    if #qList == 0 then
        imgui.TextColored(imgui.ImVec4(0.60, 0.60, 0.65, 1.0), "Nicio intrebare inregistrata in aceasta sectiune.")
        imgui.Spacing()
        return
    end
    for idx, q in ipairs(qList) do
        imgui.PushIDStr(title .. "_" .. tostring(idx))
        if q.status == "X" then
            imgui.TextColored(imgui.ImVec4(0.95, 0.28, 0.28, 1.0), "[DEPUNCTAT]")
        else
            imgui.TextColored(imgui.ImVec4(0.28, 0.85, 0.42, 1.0), "[CORECT]")
        end
        imgui.SameLine()
        imgui.TextColored(imgui.ImVec4(0.80, 0.80, 0.85, 1.0), string.format("Intrebare #%d (ora %s)", idx, q.time or "-"))

        imgui.TextColored(imgui.ImVec4(0.95, 0.95, 0.98, 1.0), "Intrebare:")
        imgui.SameLine()
        imgui.TextWrapped(q.question or "-")

        if q.candidateAnswers and #q.candidateAnswers > 0 then
            imgui.TextColored(imgui.ImVec4(0.55, 0.85, 0.98, 1.0), "Conversatie chat:")
            for _, ca in ipairs(q.candidateAnswers) do
                if ca:find("[Tester]", 1, true) then
                    imgui.PushStyleColor(imgui.Col.Text, imgui.ImVec4(0.98, 0.76, 0.45, 1.0))
                    imgui.TextWrapped("  > " .. ca)
                    imgui.PopStyleColor(1)
                else
                    imgui.PushStyleColor(imgui.Col.Text, imgui.ImVec4(0.84, 0.92, 0.98, 1.0))
                    imgui.TextWrapped("  > " .. ca)
                    imgui.PopStyleColor(1)
                end
            end
        end

        imgui.TextColored(imgui.ImVec4(0.45, 0.88, 0.82, 1.0), "Raspuns corect:")
        imgui.SameLine()
        imgui.TextWrapped(q.answer or "-")

        if q.status == "X" and #q.penalties > 0 then
            imgui.TextColored(imgui.ImVec4(0.95, 0.55, 0.25, 1.0), "Depunctare:")
            for _, penText in ipairs(q.penalties) do
                imgui.TextColored(imgui.ImVec4(0.95, 0.72, 0.48, 1.0), "  - " .. penText)
            end
        else
            imgui.TextColored(imgui.ImVec4(0.40, 0.85, 0.50, 1.0), "  Status: Raspuns corect (fara depunctare)")
        end

        if q.afkEvents and #q.afkEvents > 0 then
            for _, ae in ipairs(q.afkEvents) do
                imgui.TextColored(imgui.ImVec4(0.95, 0.35, 0.35, 1.0), "  Alerte AFK: " .. ae)
            end
        end
        imgui.Separator()
        imgui.Spacing()
        imgui.PopID()
    end
end

local function drawArchiveTab(bodyH)
    local availW = imgui.GetContentRegionAvail().x
    local listW = math.floor(availW * 0.30)

    imgui.BeginChild("##archive_list_pane", imgui.ImVec2(listW, bodyH), true)
    imgui.TextColored(imgui.ImVec4(0.95, 0.35, 0.42, 1.0), "ARHIVA LOGURI")
    imgui.Separator()

    if coloredButton("Refresh##arch_refresh", imgui.ImVec2(80, 24), 0.22, 0.35, 0.48) then
        scanArchiveFolder()
    end
    imgui.SameLine()
    imgui.TextColored(imgui.ImVec4(0.75, 0.75, 0.80, 1.0), string.format("%d loguri", #archiveState.files))

    imgui.SetNextItemWidth(-1)
    imgui.InputTextWithHint("##arch_filter", "Cauta candidat / fisier...", archiveFilterBuf, 64)
    imgui.Separator()

    local filter = trimStr(ffi.string(archiveFilterBuf)):lower()
    if #archiveState.files == 0 then
        imgui.TextWrapped("Folder gol: MoonLoader\\HelperTestLogs\\\nCopiaza aici fisierele .txt primite de la testeri si apasa Refresh.")
    else
        for i, fname in ipairs(archiveState.files) do
            if #filter == 0 or fname:lower():find(filter, 1, true) then
                local isSel = (i == archiveState.selectedIdx)
                if imgui.Selectable(fname .. "##af_" .. i, isSel) then
                    selectArchiveFile(i)
                end
            end
        end
    end
    imgui.EndChild()

    imgui.SameLine()

    imgui.BeginChild("##archive_detail_pane", imgui.ImVec2(0, bodyH), true)
    local p = archiveState.parsed
    if not p or not archiveState.selectedFile then
        imgui.TextColored(imgui.ImVec4(0.65, 0.65, 0.70, 1.0), "Selecteaza un fisier log din lista din stanga pentru a vedea intrebarile, raspunsurile corecte si depunctarile complete.")
    else
        imgui.TextColored(imgui.ImVec4(0.95, 0.80, 0.30, 1.0), "Fisier: " .. archiveState.selectedFile)
        if coloredButton("Copy Raport Complet##arch_copy", imgui.ImVec2(170, 24), 0.24, 0.34, 0.54) then
            setClipboardText(buildReadableReportFromParsed(p))
        end
        imgui.SameLine()
        if coloredButton("Trimite pe Discord##arch_dc", imgui.ImVec2(145, 24), 0.34, 0.39, 0.75) then
            sendParsedToDiscord(p, archiveState.selectedFile, archiveState.rawText)
        end
        imgui.SameLine()
        imgui.Checkbox("Text brut (.txt)##arch_raw", archiveShowRaw)
        imgui.Separator()

        if archiveShowRaw[0] then
            imgui.TextWrapped(archiveState.rawText)
        else
            imgui.Text("Candidat: ")
            imgui.SameLine()
            imgui.TextColored(imgui.ImVec4(1.0, 1.0, 1.0, 1.0), p.candidat)
            imgui.SameLine()
            imgui.Text("  |  Tester: ")
            imgui.SameLine()
            imgui.TextColored(imgui.ImVec4(0.75, 0.85, 1.0, 1.0), p.tester)

            imgui.Text("Start test: " .. p.startTest .. "  |  Ultima salvare: " .. p.lastSave)

            local vLow = p.verdict:lower()
            local vCol = imgui.ImVec4(0.95, 0.80, 0.30, 1.0)
            if vLow:find("promovat", 1, true) then
                vCol = imgui.ImVec4(0.28, 0.85, 0.42, 1.0)
            elseif vLow:find("picat", 1, true) or vLow:find("fraud", 1, true) then
                vCol = imgui.ImVec4(0.95, 0.28, 0.28, 1.0)
            end
            imgui.Text("Verdict: ")
            imgui.SameLine()
            imgui.TextColored(vCol, p.verdict)

            imgui.TextColored(imgui.ImVec4(0.55, 0.85, 0.95, 1.0), "Scor Teoretic: " .. p.scorTeoretic)
            imgui.SameLine()
            imgui.Text("  |  ")
            imgui.SameLine()
            imgui.TextColored(imgui.ImVec4(0.55, 0.95, 0.65, 1.0), "Scor Practic: " .. p.scorPractic)
            imgui.TextColored(imgui.ImVec4(0.95, 0.55, 0.35, 1.0), "Alerte AFK: " .. (p.afkSummary or "0 incidente"))
            imgui.Separator()
            imgui.Spacing()

            drawArchiveQuestionList("TEST TEORETIC - INTREBARI & RASPUNSURI", p.teoretic)
            drawArchiveQuestionList("TEST PRACTIC - INTREBARI & RASPUNSURI", p.practic)

            imgui.TextColored(imgui.ImVec4(0.95, 0.35, 0.42, 1.0), "ISTORIC CRONOLOGIC")
            imgui.Separator()
            if #p.history == 0 then
                imgui.TextColored(imgui.ImVec4(0.60, 0.60, 0.65, 1.0), "Nicio actiune inregistrata.")
            else
                for _, h in ipairs(p.history) do
                    imgui.TextWrapped(h)
                end
            end

            if #p.notes > 0 then
                imgui.Spacing()
                imgui.TextColored(imgui.ImVec4(0.95, 0.35, 0.42, 1.0), "NOTITE TESTER")
                imgui.Separator()
                for _, n in ipairs(p.notes) do
                    imgui.TextWrapped(n)
                end
            end
        end
    end
    imgui.EndChild()
end

local function drawLogSection(bodyH)
    if coloredButton("Sesiune Curenta##sub_cur", imgui.ImVec2(145, 28), uiAnim.logSubTab == "CURRENT" and 0.84 or 0.16, uiAnim.logSubTab == "CURRENT" and 0.13 or 0.20, uiAnim.logSubTab == "CURRENT" and 0.28 or 0.28) then
        uiAnim.logSubTab = "CURRENT"
    end
    imgui.SameLine(0, 8)
    if coloredButton(ic("ICON_FA_FOLDER_OPEN") .. " Arhiva Loguri##sub_arch", imgui.ImVec2(155, 28), uiAnim.logSubTab == "ARCHIVE" and 0.84 or 0.16, uiAnim.logSubTab == "ARCHIVE" and 0.13 or 0.20, uiAnim.logSubTab == "ARCHIVE" and 0.28 or 0.28) then
        uiAnim.logSubTab = "ARCHIVE"
        archiveState.needsRefresh = true
    end
    imgui.Separator()
    imgui.Spacing()

    if uiAnim.logSubTab == "ARCHIVE" then
        if archiveState.needsRefresh then
            scanArchiveFolder()
            archiveState.needsRefresh = false
        end
        drawArchiveTab(math.max(180, imgui.GetContentRegionAvail().y))
    else
        drawLogTab()
    end
end

local function drawToastOverlay()
    if #uiAnim.toasts == 0 then return end
    local now = os.clock()
    local wp = imgui.GetWindowPos()
    local ws = imgui.GetWindowSize()
    local dl = imgui.GetForegroundDrawList()

    dl:PushClipRect(wp, imgui.ImVec2(wp.x + ws.x, wp.y + ws.y), true)
    local yOffset = wp.y + 52
    for i = #uiAnim.toasts, 1, -1 do
        local t = uiAnim.toasts[i]
        local age = now - t.bornAt
        if age >= t.duration then
            table.remove(uiAnim.toasts, i)
        else
            local inProg = math.min(1.0, age / 0.20)
            local inEase = 1.0 - math.pow(1.0 - inProg, 3.0)
            local slideX = (1.0 - inEase) * 26.0
            local outAlpha = (age > (t.duration - 0.35)) and math.max(0.0, (t.duration - age) / 0.35) or 1.0
            local alpha = math.min(inEase, outAlpha)

            local ts = imgui.CalcTextSize(t.text)
            local boxW = ts.x + 24
            local boxH = 26
            local x1 = wp.x + ws.x - boxW - 14 + slideX
            local y1 = yOffset
            local bgCol = imgui.U32(0.08, 0.10, 0.15, 0.94 * alpha)
            local brCol = imgui.U32(0.22, 0.28, 0.40, 0.90 * alpha)
            local txCol = imgui.U32(0.92, 0.95, 0.98, alpha)
            if t.tone == "ok" then
                bgCol = imgui.U32(0.07, 0.20, 0.13, 0.95 * alpha)
                brCol = imgui.U32(0.18, 0.72, 0.40, 0.85 * alpha)
                txCol = imgui.U32(0.65, 0.96, 0.75, alpha)
            elseif t.tone == "warn" then
                bgCol = imgui.U32(0.24, 0.08, 0.11, 0.95 * alpha)
                brCol = imgui.U32(0.90, 0.22, 0.28, 0.90 * alpha)
                txCol = imgui.U32(1.0, 0.78, 0.80, alpha)
            end
            dl:AddRectFilled(imgui.ImVec2(x1, y1), imgui.ImVec2(x1 + boxW, y1 + boxH), bgCol, 7.0)
            dl:AddRect(imgui.ImVec2(x1, y1), imgui.ImVec2(x1 + boxW, y1 + boxH), brCol, 7.0)
            dl:AddText(imgui.ImVec2(x1 + 12, y1 + 5), txCol, t.text)
            yOffset = y1 + boxH + 6
        end
    end
    dl:PopClipRect()
end

local function drawSettingsModal(dt)
    if settingsModal.shouldOpen then
        imgui.OpenPopup("Setari HUD##settings_modal")
        settingsModal.shouldOpen = false
    end

    if imgui.BeginPopupModal("Setari HUD##settings_modal", nil, imgui.WindowFlags.AlwaysAutoResize) then
        pushFont(fonts.bold)
        imgui.TextColored(imgui.ImVec4(0.95, 0.35, 0.45, 1.0), ic("ICON_FA_COG") .. "  SETARI CRIMSON STUDIO")
        popFont(fonts.bold)
        imgui.Separator()

        if modernToggle("Auto-start cronometru la intrebare", autoTimer, dt) then saveSettings() end
        if modernToggle("Alerte sonore (10s / 00:00 / AFK)", soundAlerts, dt) then saveSettings() end
        if modernToggle("Pop-up depunctare automata la 00:00", autoPromptTimeout, dt) then saveSettings() end
        if modernToggle("Auto-trimite raspuns corect la 0.5 / 1", autoSendCorrect, dt) then saveSettings() end
        if modernToggle("Captureaza automat raspunsul din chat", autoCaptureChat, dt) then saveSettings() end
        if modernToggle("Auto-arata Referinta la click pe intrebare", autoShowRef, dt) then saveSettings() end
        imgui.Separator()
        if modernToggle("Opacitate adaptiva (estompare cand nu esti cu mouse-ul)", adaptiveOpacity, dt) then saveSettings() end
        imgui.SetNextItemWidth(260)
        if imgui.SliderFloat("Opacitate inactiva##idle_op", idleOpacity, 0.45, 1.00, "%.2f") then
            saveSettings()
        end

        imgui.Separator()
        imgui.TextColored(imgui.ImVec4(0.49, 0.83, 0.98, 1.0), "FISIER INTREBARI EXTERN (.JSON)")
        imgui.TextColored(imgui.ImVec4(0.58, 0.62, 0.70, 1.0), "MoonLoader\\config\\HelperQuestions.json")
        local jCol = externalJsonStatus.isError and imgui.ImVec4(0.95, 0.30, 0.32, 1.0) or imgui.ImVec4(0.42, 0.88, 0.55, 1.0)
        local jInfo = externalJsonStatus.message .. (externalJsonStatus.lastLoadTime and (" (" .. externalJsonStatus.lastLoadTime .. ")") or "")
        imgui.TextColored(jCol, "Status: " .. jInfo)
        if coloredButton(ic("ICON_FA_SYNC") .. " Reincarca JSON##reload_ext_json", imgui.ImVec2(160, 26), 0.16, 0.34, 0.48) then
            local okJ, msgJ = loadExternalQuestions(true)
            pushToast(okJ and ("JSON reincarcat: " .. msgJ) or msgJ, okJ and "ok" or "warn")
            if isSampAvailable() then
                sampAddChatMessage("[HelperTestLog] " .. (okJ and "{55FF77}" or "{FF5555}") .. tostring(msgJ), okJ and 0x55FF77 or 0xFF5555)
            end
        end
        imgui.SameLine(0, 8)
        if coloredButton("Reseteaza JSON Default##reset_ext_json", imgui.ImVec2(175, 26), 0.48, 0.16, 0.22) then
            imgui.CloseCurrentPopup()
            openConfirmModal(
                "Resetare HelperQuestions.json",
                "Esti sigur ca vrei sa suprascrii MoonLoader\\config\\HelperQuestions.json cu intrebarile implicite?",
                { "Toate modificarile manuale din fisierul JSON vor fi inlocuite cu valorile default." },
                imgui.ImVec4(0.95, 0.35, 0.35, 1.0),
                function()
                    local okW, errW = exportQuestionsJson(true)
                    if okW then
                        local _, msgR = loadExternalQuestions(false)
                        pushToast("JSON resetat la default!", "ok")
                        if isSampAvailable() then
                            sampAddChatMessage("[HelperTestLog] {55FF77}HelperQuestions.json resetat: " .. tostring(msgR), 0x55FF77)
                        end
                    else
                        pushToast(errW or "Eroare scriere JSON!", "warn")
                    end
                end
            )
        end

        imgui.Spacing()
        if coloredButton("Re-vezi animatia de Loading##replay_sp", imgui.ImVec2(220, 26), 0.20, 0.26, 0.38) then
            uiAnim.splashActive = true
            uiAnim.splashStart = os.clock()
            imgui.CloseCurrentPopup()
        end
        imgui.SameLine(0, 8)
        if coloredButton("Inchide##st_close", imgui.ImVec2(110, 26), 0.84, 0.13, 0.28)
           or imgui.IsKeyPressed(imgui.GetKeyIndex(imgui.Key.Escape), false) then
            imgui.CloseCurrentPopup()
        end
        imgui.EndPopup()
    end
end

imgui.OnFrame(function()
    return renderWindow[0] and not isPauseMenuActive()
end, function(player)
    local now = os.clock()
    local dt = math.min(0.05, math.max(0.001, now - uiAnim.lastFrameTime))
    uiAnim.lastFrameTime = now

    if uiAnim.captureFlash > 0 then
        uiAnim.captureFlash = math.max(0.0, uiAnim.captureFlash - dt * 2.2)
    end
    if uiAnim.phaseBanner.active and now >= uiAnim.phaseBanner.untilTime then
        uiAnim.phaseBanner.active = false
    end

    -- Adaptive hover opacity (with 0.35s leave grace) + open fade-in
    local targetAlpha = 0.97
    if adaptiveOpacity[0] and not uiAnim.splashActive and not uiAnim.miniHud then
        local anyModal = confirmModal.shouldOpen or warnModal.shouldOpen or nearbyModal.shouldOpen
            or qPickerModal.shouldOpen or candModal.shouldOpen or settingsModal.shouldOpen or moreCodesModal.shouldOpen
        if not anyModal and not uiAnim.lastWinHovered and uiAnim.unhoverTimer > 0.35 then
            targetAlpha = idleOpacity[0]
        end
    end
    uiAnim.currentAlpha = expEase(uiAnim.currentAlpha, targetAlpha, 12.0, dt)
    imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, math.max(0.08, uiAnim.currentAlpha))

    if uiAnim.miniHud then
        drawMiniHudWindow(dt)
        imgui.PopStyleVar(1)
        return
    end

    imgui.SetNextWindowSize(imgui.ImVec2(1020, 640), imgui.Cond.FirstUseEver)
    local winFlags = imgui.WindowFlags.NoTitleBar + imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoScrollWithMouse
    if imgui.Begin("CRIMSON Helper TestLog##main_win", renderWindow, winFlags) then
        local anyPopupOpen = imgui.IsPopupOpen("Confirmare Actiune##confirm_modal")
            or imgui.IsPopupOpen("Avertisment Faza##warn_modal")
            or imgui.IsPopupOpen("Jucatori Langa Tine##nearby_popup")
            or imgui.IsPopupOpen("Selecteaza Intrebare##qpicker_modal")
            or imgui.IsPopupOpen("Candidat & Canal##cand_modal")
            or imgui.IsPopupOpen("Setari HUD##settings_modal")
            or imgui.IsPopupOpen("Alte Coduri##more_codes_modal")
            or imgui.IsPopupOpen("##hamburger_drawer")

        local hoveredNow = imgui.IsWindowHovered(imgui.HoveredFlags.RootAndChildWindows + imgui.HoveredFlags.AllowWhenBlockedByPopup)
            or imgui.IsAnyItemHovered()
            or anyPopupOpen
        uiAnim.lastWinHovered = hoveredNow
        if hoveredNow then
            uiAnim.unhoverTimer = 0.0
        else
            uiAnim.unhoverTimer = uiAnim.unhoverTimer + dt
        end

        if uiAnim.splashActive then
            drawSplashScreen()
        else
            uiAnim.studioFadeIn = expEase(uiAnim.studioFadeIn, 1.0, 10.0, dt)
            imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, math.max(0.05, uiAnim.currentAlpha * uiAnim.studioFadeIn))

            drawHeaderBar()
            imgui.Separator()
            imgui.Spacing()

            if uiAnim.phaseBanner.active then
                imgui.PushStyleColor(imgui.Col.ChildBg, imgui.ImVec4(0.10, 0.28, 0.18, 0.92))
                imgui.BeginChild("##phase_banner", imgui.ImVec2(-1, 42), true, imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoScrollWithMouse)
                imgui.PopStyleColor(1)
                pushFont(fonts.semibold)
                imgui.TextColored(imgui.ImVec4(0.55, 0.98, 0.72, 1.0), ic("ICON_FA_CHECK") .. "  " .. uiAnim.phaseBanner.text .. "   |   " .. uiAnim.phaseBanner.sub)
                popFont(fonts.semibold)
                imgui.EndChild()
                imgui.Spacing()
            end

            -- Subtle smooth fade when switching tabs or questions (never resets on timer ticks)
            local stageKey = activeTab .. ":" .. tostring(activeTab == "QP" and uiAnim.selectedIdxQP or (activeTab == "QT" and uiAnim.selectedIdxQT or 0))
            if stageKey ~= uiAnim.lastStageKey then
                uiAnim.lastStageKey = stageKey
                uiAnim.stageAlpha = 0.25
            end
            uiAnim.stageAlpha = expEase(uiAnim.stageAlpha, 1.0, 14.0, dt)
            imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, math.max(0.05, uiAnim.currentAlpha * uiAnim.studioFadeIn * uiAnim.stageAlpha))

            local workH = math.max(200, imgui.GetContentRegionAvail().y)
            if activeTab == "QT" or activeTab == "QP" then
                drawFocusStage(activeTab, dt)

                -- Keyboard shortcuts Left/Right for questions when not typing
                local io = imgui.GetIO()
                if not io.WantTextInput and not sampIsChatInputActive() and not sampIsDialogActive()
                   and not anyPopupOpen and not uiAnim.splashActive then
                    local list = getFocusList(activeTab)
                    local idx = getFocusIndex(activeTab, #list)
                    if imgui.IsKeyPressed(imgui.GetKeyIndex(imgui.Key.LeftArrow), false) then
                        setFocusIndex(activeTab, idx - 1, #list)
                    elseif imgui.IsKeyPressed(imgui.GetKeyIndex(imgui.Key.RightArrow), false) then
                        setFocusIndex(activeTab, idx + 1, #list)
                    end
                end
            else
                imgui.BeginChild("##main_stage_child", imgui.ImVec2(-1, workH), true)
                drawSubtleCardGradient(0.88, 0.11, 0.28, 0.05, 0.28)
                if activeTab == "INTRO" then
                    drawIntroTab()
                elseif activeTab == "QC" then
                    drawQCTab()
                elseif activeTab == "LOG" then
                    drawLogSection(workH)
                end
                imgui.EndChild()
            end
            imgui.PopStyleVar(1)
            imgui.PopStyleVar(1)

            drawToastOverlay()
            drawHamburgerPopup(dt)
        end

        -- Top-level Confirmation Modal (with Enter / Escape shortcuts)
        if confirmModal.shouldOpen then
            imgui.OpenPopup("Confirmare Actiune##confirm_modal")
            confirmModal.shouldOpen = false
        end

        if imgui.BeginPopupModal("Confirmare Actiune##confirm_modal", nil, imgui.WindowFlags.AlwaysAutoResize) then
            pushFont(fonts.bold)
            imgui.TextColored(confirmModal.color, confirmModal.title)
            popFont(fonts.bold)
            imgui.Separator()
            imgui.TextWrapped(confirmModal.description)
            imgui.Spacing()

            if #confirmModal.detailLines > 0 then
                imgui.BeginChild("##modal_details", imgui.ImVec2(480, 140), true)
                for _, dl in ipairs(confirmModal.detailLines) do
                    imgui.TextWrapped(dl)
                end
                imgui.EndChild()
                imgui.Spacing()
            end

            local doConfirm = coloredButton("Confirma##modal_yes", imgui.ImVec2(140, 28), 0.16, 0.56, 0.28)
                or imgui.IsKeyPressed(imgui.GetKeyIndex(imgui.Key.Enter), false)
            imgui.SameLine()
            local doCancel = coloredButton("Anuleaza##modal_no", imgui.ImVec2(140, 28), 0.52, 0.16, 0.20)
                or imgui.IsKeyPressed(imgui.GetKeyIndex(imgui.Key.Escape), false)

            if doConfirm then
                local cb = confirmModal.onConfirm
                confirmModal.onConfirm = nil
                imgui.CloseCurrentPopup()
                if cb then cb() end
            elseif doCancel then
                confirmModal.onConfirm = nil
                imgui.CloseCurrentPopup()
            end
            imgui.EndPopup()
        end

        -- Top-level Phase Guardrail Warning Modal
        if warnModal.shouldOpen then
            imgui.OpenPopup("Avertisment Faza##warn_modal")
            warnModal.shouldOpen = false
        end

        if imgui.BeginPopupModal("Avertisment Faza##warn_modal", nil, imgui.WindowFlags.AlwaysAutoResize) then
            pushFont(fonts.bold)
            imgui.TextColored(imgui.ImVec4(0.95, 0.72, 0.20, 1.0), warnModal.title)
            popFont(fonts.bold)
            imgui.Separator()
            imgui.SetNextItemWidth(420)
            imgui.TextWrapped(warnModal.message)
            imgui.Spacing()
            if coloredButton("Am inteles##warn_ok", imgui.ImVec2(140, 28), 0.72, 0.16, 0.22)
               or imgui.IsKeyPressed(imgui.GetKeyIndex(imgui.Key.Escape), false)
               or imgui.IsKeyPressed(imgui.GetKeyIndex(imgui.Key.Enter), false) then
                imgui.CloseCurrentPopup()
            end
            imgui.EndPopup()
        end

        -- Top-level Nearby Players Modal
        if nearbyModal.shouldOpen then
            imgui.OpenPopup("Jucatori Langa Tine##nearby_popup")
            nearbyModal.shouldOpen = false
        end

        if imgui.BeginPopupModal("Jucatori Langa Tine##nearby_popup", nil, imgui.WindowFlags.AlwaysAutoResize) then
            imgui.TextColored(imgui.ImVec4(0.55, 0.85, 0.98, 1.0), "Selecteaza candidatul din apropiere (< 25m):")
            imgui.Separator()
            if #nearbyModal.players == 0 then
                imgui.TextWrapped("Nu s-a gasit niciun jucator in apropiere.")
            else
                imgui.BeginChild("##nearby_list", imgui.ImVec2(360, 180), true)
                for _, pl in ipairs(nearbyModal.players) do
                    local lbl = string.format("[%d] %s (%.1fm)", pl.id, pl.name, pl.dist)
                    if imgui.Selectable(lbl .. "##nb_" .. pl.id, false) then
                        imgui.StrCopy(candidateBuf, pl.name)
                        candidateIdInt[0] = pl.id
                        imgui.CloseCurrentPopup()
                    end
                end
                imgui.EndChild()
            end
            imgui.Spacing()
            if coloredButton("Inchide##nb_close", imgui.ImVec2(120, 26), 0.45, 0.20, 0.22)
               or imgui.IsKeyPressed(imgui.GetKeyIndex(imgui.Key.Escape), false) then
                imgui.CloseCurrentPopup()
            end
            imgui.EndPopup()
        end

        -- Top-level Question Picker & Extra Question Modal
        if qPickerModal.shouldOpen then
            imgui.OpenPopup("Selecteaza Intrebare##qpicker_modal")
            qPickerModal.shouldOpen = false
        end

        if imgui.BeginPopupModal("Selecteaza Intrebare##qpicker_modal", nil, imgui.WindowFlags.AlwaysAutoResize) then
            local secCode = (activeTab == "QP") and "QP" or "QT"
            local list = getFocusList(secCode)
            local curIdx = getFocusIndex(secCode, #list)
            pushFont(fonts.bold)
            imgui.TextColored(imgui.ImVec4(0.95, 0.35, 0.45, 1.0), "Selecteaza Intrebare (" .. secCode .. ")")
            popFont(fonts.bold)
            imgui.Separator()

            imgui.BeginChild("##qpicker_grid", imgui.ImVec2(480, 210), true)
            for i, qItem in ipairs(list) do
                imgui.PushIDInt(i)
                local rec = session.questions[qItem.id]
                local r, g, b = 0.16, 0.20, 0.30
                if i == curIdx then
                    r, g, b = 0.84, 0.13, 0.28
                elseif rec and #rec.penalties > 0 then
                    r, g, b = 0.62, 0.15, 0.18
                elseif rec and rec.markedCorrect then
                    r, g, b = 0.14, 0.45, 0.26
                elseif rec and rec.asked then
                    r, g, b = 0.14, 0.34, 0.48
                end
                if coloredButton(qItem.id, imgui.ImVec2(110, 28), r, g, b) then
                    setFocusIndex(secCode, i, #list)
                    imgui.CloseCurrentPopup()
                end
                if (i % 4) ~= 0 and i < #list then
                    imgui.SameLine(0, 6)
                end
                imgui.PopID()
            end
            imgui.EndChild()

            imgui.Spacing()
            imgui.SetNextItemWidth(330)
            imgui.InputTextWithHint("##extra_q_modal", "+ Scrie o intrebare extra...", extraQuestionBuf, 192)
            imgui.SameLine(0, 6)
            if coloredButton("Trimite Extra##send_ex_m", imgui.ImVec2(142, 0), 0.15, 0.42, 0.30) then
                askExtraQuestion(secCode)
                local newList = getFocusList(secCode)
                setFocusIndex(secCode, #newList, #newList)
                imgui.CloseCurrentPopup()
            end

            imgui.Spacing()
            if coloredButton("Inchide##qp_close", imgui.ImVec2(120, 26), 0.22, 0.26, 0.35)
               or imgui.IsKeyPressed(imgui.GetKeyIndex(imgui.Key.Escape), false) then
                imgui.CloseCurrentPopup()
            end
            imgui.EndPopup()
        end

        -- Top-level Candidate, Tester & Channel Modal
        if candModal.shouldOpen then
            imgui.OpenPopup("Candidat & Canal##cand_modal")
            candModal.shouldOpen = false
        end

        if imgui.BeginPopupModal("Candidat & Canal##cand_modal", nil, imgui.WindowFlags.AlwaysAutoResize) then
            pushFont(fonts.bold)
            imgui.TextColored(imgui.ImVec4(0.49, 0.83, 0.98, 1.0), "CANDIDAT, TESTER & CANAL CHAT")
            popFont(fonts.bold)
            imgui.Separator()

            imgui.Text("Nume Candidat:")
            imgui.SameLine(120)
            imgui.SetNextItemWidth(180)
            imgui.InputTextWithHint("##m_cand", "Nume jucator...", candidateBuf, 64)

            imgui.Text("ID Candidat:")
            imgui.SameLine(120)
            imgui.SetNextItemWidth(85)
            imgui.InputInt("##m_cid", candidateIdInt, 0, 0)
            imgui.SameLine(0, 6)
            if coloredButton("Preia##m_preia", imgui.ImVec2(60, 0), 0.18, 0.28, 0.42) then
                local pid = candidateIdInt[0]
                if isSampAvailable() and sampIsPlayerConnected(pid) then
                    local nick = sampGetPlayerNickname(pid)
                    if nick and #nick > 0 then imgui.StrCopy(candidateBuf, nick) end
                end
            end
            imgui.SameLine(0, 6)
            if coloredButton(ic("ICON_FA_USERS") .. " Langa mine##m_nb", imgui.ImVec2(105, 0), 0.20, 0.34, 0.48) then
                imgui.CloseCurrentPopup()
                scanNearbyPlayers()
            end

            imgui.Text("Tester:")
            imgui.SameLine(120)
            imgui.SetNextItemWidth(180)
            if imgui.InputText("##m_tester", testerBuf, 64) then
                testerManuallyEdited = (#trimStr(ffi.string(testerBuf)) > 0)
            end
            imgui.SameLine(0, 6)
            if coloredButton(ic("ICON_FA_SYNC") .. " Auto##m_tsync", imgui.ImVec2(68, 0), 0.18, 0.24, 0.34) then
                syncLocalTesterName(true)
            end

            imgui.Text("Canal Chat:")
            imgui.SameLine(120)
            imgui.SetNextItemWidth(140)
            if imgui.BeginCombo("##m_chan", CHANNEL_PRESETS[channelIdx].label) then
                for i, preset in ipairs(CHANNEL_PRESETS) do
                    if imgui.Selectable(preset.label, i == channelIdx) then
                        channelIdx = i
                        saveSettings()
                    end
                end
                imgui.EndCombo()
            end
            if CHANNEL_PRESETS[channelIdx].prefix == nil then
                imgui.SameLine(0, 6)
                imgui.SetNextItemWidth(90)
                if imgui.InputText("##m_cpref", customPrefixBuf, 32) then saveSettings() end
            end

            imgui.Text("Delay Chat (ms):")
            imgui.SameLine(120)
            imgui.SetNextItemWidth(100)
            if imgui.InputInt("##m_delay", delayMsInt, 100, 200) then
                if delayMsInt[0] < 500 then delayMsInt[0] = 500 end
                if delayMsInt[0] > 5000 then delayMsInt[0] = 5000 end
                saveSettings()
            end

            imgui.Spacing()
            if coloredButton("Inchide##m_cand_ok", imgui.ImVec2(120, 28), 0.84, 0.13, 0.28)
               or imgui.IsKeyPressed(imgui.GetKeyIndex(imgui.Key.Escape), false) then
                imgui.CloseCurrentPopup()
            end
            imgui.EndPopup()
        end

        -- Top-level Settings Modal
        drawSettingsModal(dt)

        -- Top-level More Codes Modal
        if moreCodesModal.shouldOpen then
            imgui.OpenPopup("Alte Coduri##more_codes_modal")
            moreCodesModal.shouldOpen = false
        end

        if imgui.BeginPopupModal("Alte Coduri##more_codes_modal", nil, imgui.WindowFlags.AlwaysAutoResize) then
            pushFont(fonts.bold)
            imgui.TextColored(imgui.ImVec4(0.95, 0.35, 0.45, 1.0), "ALTE CODURI & FINALIZARE")
            popFont(fonts.bold)
            imgui.Separator()
            local isTT = (session.phase == "TEORETIC")
            local isTP = (session.phase == "PRACTIC")

            if coloredButton("PiTT (Picat Teoretic)", imgui.ImVec2(175, 28), isTT and 0.68 or 0.20, isTT and 0.15 or 0.22, isTT and 0.20 or 0.28) then
                imgui.CloseCurrentPopup()
                requestTransition("PiTT")
            end
            imgui.SameLine(0, 8)
            if coloredButton("PiTP (Picat Practic)", imgui.ImVec2(175, 28), isTP and 0.68 or 0.20, isTP and 0.15 or 0.22, isTP and 0.20 or 0.28) then
                imgui.CloseCurrentPopup()
                requestTransition("PiTP")
            end

            if coloredButton("FrT (Fraudare - 180 zile interdictie)", imgui.ImVec2(358, 28), 0.52, 0.10, 0.26) then
                imgui.CloseCurrentPopup()
                requestTransition("FrT")
            end

            if coloredButton("PrTT (Trecut Teoretic)", imgui.ImVec2(175, 26), isTT and 0.16 or 0.20, isTT and 0.54 or 0.22, isTT and 0.30 or 0.28) then
                imgui.CloseCurrentPopup()
                requestTransition("PrTT")
            end
            imgui.SameLine(0, 8)
            if coloredButton("PrTP (Trecut Practic)", imgui.ImVec2(175, 26), isTP and 0.16 or 0.20, isTP and 0.54 or 0.22, isTP and 0.30 or 0.28) then
                imgui.CloseCurrentPopup()
                requestTransition("PrTP")
            end

            imgui.Spacing()
            if coloredButton("Inchide##mc_close", imgui.ImVec2(120, 26), 0.22, 0.26, 0.35)
               or imgui.IsKeyPressed(imgui.GetKeyIndex(imgui.Key.Escape), false) then
                imgui.CloseCurrentPopup()
            end
            imgui.EndPopup()
        end
    end
    imgui.End()
    imgui.PopStyleVar(1)
end)

-- ============================================================================
-- MAIN LOOP & COMMANDS
-- ============================================================================

local function toggleMainWindow()
    renderWindow[0] = not renderWindow[0]
    if renderWindow[0] then
        uiAnim.lastFrameTime = os.clock()
        uiAnim.currentAlpha = 0.0
        uiAnim.lastWinHovered = true
        uiAnim.unhoverTimer = 0.0
        if not uiAnim.splashPlayedOnce then
            uiAnim.splashPlayedOnce = true
            uiAnim.splashActive = true
            uiAnim.splashStart = os.clock()
        end
    end
end

function main()
    while not isSampAvailable() do
        wait(100)
    end

    local okJson, jsonMsg = loadExternalQuestions(true)
    if not okJson then
        sampAddChatMessage("[HelperTestLog] {FF5555}" .. tostring(jsonMsg), 0xFF5555)
    end
    loadSettings()
    syncLocalTesterName(true)

    sampRegisterChatCommand("testlog", function(arg)
        if arg and trimStr(arg):lower() == "reload" then
            local okR, msgR = loadExternalQuestions(true)
            pushToast(okR and ("JSON reincarcat: " .. msgR) or msgR, okR and "ok" or "warn")
            sampAddChatMessage("[HelperTestLog] " .. (okR and "{55FF77}" or "{FF5555}") .. tostring(msgR), okR and 0x55FF77 or 0xFF5555)
        else
            toggleMainWindow()
        end
    end)

    sampRegisterChatCommand("testlogreload", function()
        local okR, msgR = loadExternalQuestions(true)
        pushToast(okR and ("JSON reincarcat: " .. msgR) or msgR, okR and "ok" or "warn")
        sampAddChatMessage("[HelperTestLog] " .. (okR and "{55FF77}" or "{FF5555}") .. tostring(msgR), okR and 0x55FF77 or 0xFF5555)
    end)

    sampAddChatMessage("[HelperTestLog] {55FF77}Incarcat! Foloseste {FFFFFF}/testlog {55FF77}sau {FFFFFF}F9 {55FF77}pentru GUI, {FFFFFF}/testlogreload {55FF77}pentru JSON.", 0xDC143C)

    while true do
        wait(0)
        local nowLoop = os.clock()
        updateTimer()
        if (nowLoop - lastNickCheckTime) >= 1.0 then
            lastNickCheckTime = nowLoop
            syncLocalTesterName(false)
        end

        if (nowLoop - afkState.lastPollTime) >= 0.25 then
            afkState.lastPollTime = nowLoop
            updateAfkDetector()
        end

        if webhookStatus.busy and webhookStatus.thread then
            local st = webhookStatus.thread:status()
            if st == "completed" then
                local ok, statusCode, errMsg = webhookStatus.thread:get()
                webhookStatus.busy = false
                webhookStatus.thread = nil
                if ok then
                    webhookStatus.isError = false
                    webhookStatus.text = string.format("Trimis pe Discord cu succes (HTTP %d)!", statusCode or 200)
                    pushToast("Trimis pe Discord!", "ok")
                    sampAddChatMessage("[HelperTestLog] {55FF77}" .. webhookStatus.text, 0x55FF77)
                else
                    webhookStatus.isError = true
                    webhookStatus.text = "Eroare Discord: " .. tostring(errMsg or "necunoscuta")
                    pushToast("Eroare Discord!", "warn")
                    sampAddChatMessage("[HelperTestLog] {FF5555}" .. webhookStatus.text, 0xFF5555)
                end
            elseif st == "failed" then
                local _, errMsg = webhookStatus.thread:get()
                webhookStatus.busy = false
                webhookStatus.thread = nil
                webhookStatus.isError = true
                webhookStatus.text = "Eroare thread Discord: " .. tostring(errMsg or "necunoscuta")
            end
        end

        if wasKeyPressed(vkeys.VK_F9) and not sampIsChatInputActive() and not sampIsDialogActive() then
            toggleMainWindow()
        end

        if #chatQueue > 0 then
            local now = os.clock()
            local delaySec = (delayMsInt[0] or 1300) / 1000.0
            if (now - lastSentTime) >= delaySec then
                local item = table.remove(chatQueue, 1)
                local sendStr = (type(item) == "table") and item.send or tostring(item)
                local bodyStr = (type(item) == "table") and item.body or sendStr
                recordModSent(bodyStr)
                sampSendChat(sendStr)
                lastSentTime = now
                if #chatQueue == 0 then
                    uiAnim.chatQueueTotal = 0
                end
            end
        end
    end
end
