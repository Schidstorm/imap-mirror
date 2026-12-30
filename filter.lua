-- type Mail struct {
-- 	From   []Address
-- 	Bcc    []Address
-- 	Cc     []Address
-- 	To     []Address
-- 	Sender []Address

-- 	Subject string
-- 	Date    time.Time
-- }

-- type Address struct {
-- 	Name  string
-- 	Email string
-- }

local onlyMailboxes = {
    "INBOX",
}

local rechnungenMailbox = "INBOX.Rechnungen"
local rechnungenSenders = {
    "service@paypal.de"
}

local rechnungenSubjects = {
    "Rechnung",
    "Invoice"
}

-- Wanted mail that a broader reject rule would catch.
-- Both fields are plain substrings and both must match.
local keepRules = {
    { sender="rechnungsstelle@1und1.de", subject="Rechnung" },
    { sender="@kundenservice.vodafone.com", subject="Rechnung" },
    { sender="@tm.openai.com", subject="API key expiration" },
    { sender="@tm1.openai.com", subject="API key expiration" },
    { sender="info@rheinnatur.de", subject="deine Bestellung" },
    { sender="dominik@schidlowski.eu", subject="[nas.schidlow.ski]" },
}

local rejectSenders = {
    "newsletter",
    "service.web-explorer.de",
    "produktnews@fleurop.de",
    "devevents@cloud.ebnermedia.de",
    "membership@sunspec.org",
    "service-news@1und1.de",
    "smartereveryday.com",
    "jenifer@aicapital.ae",
    "mail.xing.com",
    "dev@kubernetes.io",
    "kwk@1und1.de",
    "atmnews",
    "aws-marketing-email-replies@amazon.com",
    "news-noreply@google.com",
    "connect.etoro.com",
    "jem@fgkplaw.com",
    "no-reply@2r6ci.m-sender-sib.com",
    "junico.de",
    "info@ionos.de",
    "info@reply.de.shop-canda.com",
    "codeanywhere.net",
    "komoot.de",
    "news@nvidia.com",
    "sunspec.org",
    "loremachine@substack.com",
    "no-reply@shelly.cloud",
    "gaming@nvgaming.nvidia.com",
    "product-line.de",
    "update@grafana.com",
    "noreply@buhl.de",
    "infoservice.heise.de",
    "reviews.io",
    "thelbma.org",
    "email.openai.com",
    "k8slens.dev",
    "minecraft-schematics.com",
    "deviantart.com",
    "email.united-domains.de",
    "daily.dev",
    "traffic-meile.de",
    "nebenan.de",
    "info@wickedcushions.com",
    "mail@team.kodekloud.com",
    "community@playdeltaforce.com",
    "ifttt.com",
    "tiscali.it",
    "promotion@aliexpress.com",
    "workwise.com",
    "workwise.io",
    "kundenservice.vodafone.com",
    "@microsoftstore.microsoft.com",
    "aliexpress.com",
    "news.traderepublic.com",
    "thegreatcoursesplus.com",
    "loremachine.world",
    "eff.org",
    "startnext.com",
    "1und1.de",
    "promotion",
    "news2you.de",
    "postman.com",
    "news.paypal.com",
    "thegreatcourses.com",
    "liolam.com",
    "masagas.es",
    "tphpd.com",
    "facebookmail.com",
    "career",
    "recruiting",
    "hiring",
    "jobboard",
    "jobalert",
    "job-opportunity",
    "careers",
    "@my.check24.de",
    "@logic.nl",
    "@m.plex.tv",
    "@discuss.kde.org",
    "welcome@openrouter.ai",
    "@email.claude.com",
    "@e.godaddy.com",
    "@email.microsoft.com",
    "@customeremail.microsoftrewards.com",
    "ionos-for-Unicef@ionos.de",
    "@ki-snack.de",
    "@peoplepositive.com",
    "info@rheinnatur.de",
    "doesnotexist@bestell.bar",
}

-- Senders of both wanted mail and advertising. Everything is kept except
-- subjects that match one of the Lua patterns.
local rejectAdvertising = {
    {
        sender="zap-hosting.com",
        subjects={
            "Black Friday",
            "Gutscheincode",
            "ZAPtember",
            "Gratisguthaben",
            "Guthaben für deine Meinung",
            "Affiliate",
            "Wir vermissen [Dd]ich",
            "Jetzt oder nie",
            "Nur noch heute",
            "Dein Code läuft bald aus",
            "%d+ ?%%",
            "für %d[%d,.]* ?€",
            "[Ss]erver %d[%d,.]* ?€",
            "spart ",
            "Hol dir ",
            "hol dir ",
            "Modpack",
            "Modrinth",
            "Click%-Installer",
            "Minecraft .*ist da",
            "jetzt verfügbar",
            "jetzt erhältlich",
        },
    },
}

local rejectSendersRegex = {
    ".*news.*@.*",
    -- numeric throwaway domains: abc.def@485323086.com
    "@%d%d%d%d%d%d+%.com$",
    -- random throwaway domains: RAOW.vz9iggo5@ysaxgw9jp.y9xze5qadsx3e.nl
    "^%u%u+%.%w+@%w+%.%w+%.nl$",
    "^%u%u+%.%w+@%w+%.%w+%.de$",
}

local rejectSubjects = {
    ".*news.*@.*",
    ".*Sichern +Sie +sich.*",
    ".*Cloud Drive.*",
    ".*WifiBoostPro.*",
    ".*Einbruchschutz.*",
    ".*digitales Leben.*",
    ".*Lieblingsprodukte.*kostenlos.*",
    ".*Preisvorteil exklusiv.*",
    ".*Abridged.*",
    ".*summary.*",
    ".*paper.*",
    ".*papers.*",
    ".*newsletter.*",
    ".*news.*",
    ".*job.*",
    ".*jobs.*",
    ".*career.*",
    ".*careers.*",
    ".*hiring.*",
    ".*recruit.*",
    ".*vacancy.*",
    "Diat",
    "[sS]ale",
    "👍 ODER 👎",
    "👍 OR 👎",
    "Studentenangebot",
    "[eE]xklusiv",
    "Join me",
    "Finanzierung",
    "Pflege",
    ".*Facebook-Code.*",
    ".*Facebook code.*",
    ".*dein Facebook-Code.*",
    ".*facebook-code.*",
    ".*[Ww]ebinar.*",
}

local function assertEqual(a, b)
    if a ~= b then
        error("Expected " .. a .. " to be equal to " .. b)
    end
end

local function stringContains(str, substr)
    return string.find(str, substr, nil, true) ~= nil
end

local function stringMatches(str, pattern)
    return string.match(str, pattern) ~= nil
end

function TestStringContains()
    assertEqual(stringContains("hello world", "world"), true)
    assertEqual(stringContains("hello world", "worlds"), false)
    assertEqual(stringContains("hello world", "hello"), true)
    assertEqual(stringContains("hello world", "hell"), true)
    assertEqual(stringContains("hello world", ""), true)
    assertEqual(stringContains("", "world"), false)
end

function TestStringMatches()
    assertEqual(stringMatches("Sichern Sie sich Ihre Mini-Überwachungskamera mit 50 % Rabatt", ".*Sichern +Sie +sich.*"), true)
    assertEqual(stringMatches("Musik neu erleben - jetzt entdecken", ".*Lieblingsprodukte.*kostenlos.*"), false)
    assertEqual(stringMatches("Important update regarding your Cloud Drive", ".*Cloud Drive.*"), true)
end

local function addressesContainsEmail(addrs, substr)
    for _, addr in ipairs(addrs) do
        if stringContains(addr.Email, substr) then
            return true
        end
    end
    return false
end

function TestAddressesContainsEmail()
    local addrs = {
        { Email="test@google.com" },
        { Email="keinTest@heise.de" },
    }

    assertEqual(addressesContainsEmail(addrs, "google"), true)
    assertEqual(addressesContainsEmail(addrs, "heise"), true)
    assertEqual(addressesContainsEmail(addrs, "test"), true)
    assertEqual(addressesContainsEmail(addrs, "keinTest"), true)
    assertEqual(addressesContainsEmail(addrs, "heise.de"), true)
    assertEqual(addressesContainsEmail(addrs, "google.com"), true)
    assertEqual(addressesContainsEmail(addrs, "heise.com"), false)
end

-- https://www.lua.org/manual/5.1/manual.html#5.4.1
local function addressesContainsEmailRegex(addrs, substr)
    for _, addr in ipairs(addrs) do
        if string.match(addr.Email, substr) then
            return true
        end
    end
    return false
end

function TestAddressesContainsEmailRegex()
    local addrs = {
        { Email="test@google.com" },
        { Email="keinTest@heise.de" },
    }

    assertEqual(addressesContainsEmailRegex(addrs, "goog.*"), true)
    assertEqual(addressesContainsEmailRegex(addrs, ".*heise.*"), true)
    assertEqual(addressesContainsEmailRegex(addrs, ".*[tT]est.*"), true)
end


local function doMailboxesContain(mailboxes, mailbox)
    for _, mb in ipairs(mailboxes) do
        if mb == mailbox then
            return true
        end
    end
    return false
end

function TestDoMailboxesContain()
    assertEqual(doMailboxesContain({"INBOX"}, "INBOX"), true)
    assertEqual(doMailboxesContain({"INBOX"}, "INBOX.Rechnungen"), false)
    assertEqual(doMailboxesContain({"INBOX", "INBOX.Rechnungen"}, "INBOX.Rechnungen"), true)
    assertEqual(doMailboxesContain({"INBOX", "INBOX.Rechnungen"}, "INBOX"), true)
    assertEqual(doMailboxesContain({"INBOX", "INBOX.Rechnungen"}, "INBOX.Something"), false)
end

local function accept()
    return { kind="noop" }
end

local function reject()
    return { kind="delete" }
end

local function move(target)
    return { kind="move", target=target }
end

local function containsFrom(subject, item)
    if addressesContainsEmail(subject.Sender, item) then
        return true
    end

    if addressesContainsEmail(subject.From, item) then
        return true
    end

    return false
end

local function containsFromRegex(subject, item)
    if addressesContainsEmailRegex(subject.Sender, item) then
        return true
    end

    if addressesContainsEmailRegex(subject.From, item) then
        return true
    end

    return false
end

local function doesMatch(subject, list, matcher) 
    for _, item in ipairs(list) do
        if matcher(subject, item) then
            return true
        end
    end

    return false
end

local function isKept(subject)
    for _, rule in ipairs(keepRules) do
        if containsFrom(subject, rule.sender) and stringContains(subject.Subject, rule.subject) then
            return true
        end
    end

    return false
end

local function isAdvertising(subject)
    for _, rule in ipairs(rejectAdvertising) do
        if containsFrom(subject, rule.sender) then
            for _, pattern in ipairs(rule.subjects) do
                if stringMatches(subject.Subject, pattern) then
                    return true
                end
            end
        end
    end

    return false
end

-- Spam with only a display name in From arrives without any address.
local function hasNoSender(subject)
    return #subject.From == 0 and #subject.Sender == 0
end

function Filter(subject, mailbox)
    if mailbox ~= "INBOX" then
        return accept()
    end

    if not doMailboxesContain(onlyMailboxes, mailbox) then
        return accept()
    end

    -- MOVE rechnungen
    if doesMatch(subject, rechnungenSenders, containsFrom) then
        print("FOUND IT! Moving mail")
        return move(rechnungenMailbox)
    end

    -- KEEP wanted mail
    if isKept(subject) then
        return accept()
    end

    -- REJECT without sender address
    if hasNoSender(subject) then
        print("FOUND IT! Rejecting mail (no sender)")
        return reject()
    end

    -- REJECT by sender
    if doesMatch(subject, rejectSenders, containsFrom) then
        print("FOUND IT! Rejecting mail (sender)")
        return reject()
    end

    -- REJECT advertising of senders that also send wanted mail
    if isAdvertising(subject) then
        print("FOUND IT! Rejecting mail (advertising)")
        return reject()
    end

    -- REJECT by sender regex
    if doesMatch(subject, rejectSendersRegex, containsFromRegex) then
        print("FOUND IT! Rejecting mail (regex)")
        return reject()
    end

    -- REJECT by subject
    for _, sub in ipairs(rejectSubjects) do
        if stringMatches(subject.Subject, sub) then
            print("FOUND IT! Rejecting mail (subject)")
            return reject()
        end
    end 

    return accept()
end

function TestFilter()
    local subject = {
        From = { { Email="newsletter@google.com" } },
        Sender = { },
        Subject = "Hello world",
    }

    assertEqual(Filter(subject, "INBOX").kind, "delete")
    assertEqual(Filter(subject, "INBOX.Rechnungen").kind, "noop")

    local spamSubject = {
        From = { { Email="offers@example.com" } },
        Sender = { },
        Subject = "Sichern Sie sich Ihre Mini-Überwachungskamera mit 50 % Rabatt",
    }

    assertEqual(Filter(spamSubject, "INBOX").kind, "delete")

end

function TestFacebookMailSpam()
    local facebookSubject = {
        From = { { Email="security@facebookmail.com" } },
        Sender = { },
        Subject = "205880 ist dein Facebook-Code.",
    }

    assertEqual(Filter(facebookSubject, "INBOX").kind, "delete")
end

function TestGenericNewsletterSpam()
    local newsletterSubject = {
        From = { { Email="marketing@example.com" } },
        Sender = { },
        Subject = "Abridged summary of your weekly updates",
    }

    assertEqual(Filter(newsletterSubject, "INBOX").kind, "delete")
end

function TestLegitimateFacebookSubject()
    local legitimateSubject = {
        From = { { Email="facebook.com" } },
        Sender = { },
        Subject = "Your Facebook account update",
    }

    assertEqual(Filter(legitimateSubject, "INBOX").kind, "noop")
end

local function filterKind(email, subject)
    local from = {}
    if email ~= nil then
        from = { { Email=email } }
    end

    return Filter({ From = from, Sender = { }, Subject = subject }, "INBOX").kind
end

function TestThrowawaySenders()
    assertEqual(filterKind(nil, "Ihr Gutschein"), "delete")
    assertEqual(filterKind("pT4YZph.apEcCQ2wk@485323086.com", "Ihr Paket wartet"), "delete")
    assertEqual(filterKind("RAOW.vz9iggo5@ysaxgw9jp.y9xze5qadsx3e.nl", "Hallo"), "delete")
    assertEqual(filterKind("ND.l4dysxz@r0n218.5xqw0is1cy3w.de", "Hallo"), "delete")
    assertEqual(filterKind("someone@163.com", "Hallo"), "noop")
    assertEqual(filterKind("max.mustermann@mail.example.de", "Hallo"), "noop")
end

function TestKeepRules()
    assertEqual(filterKind("rechnungsstelle@1und1.de", "Ihre 1&1 Rechnung"), "noop")
    assertEqual(filterKind("empfehlen@1und1.de", "Ihre Empfehlung wird belohnt"), "delete")
    assertEqual(filterKind("noreply@tm.openai.com", "Your daily API key expiration summary"), "noop")
    assertEqual(filterKind("info@rheinnatur.de", "Vielen Dank für deine Bestellung"), "noop")
    assertEqual(filterKind("info@rheinnatur.de", "Heute ist Black Friday bei RheinNatur"), "delete")
    assertEqual(filterKind("support@bestell.bar", "E-Mail-Adresse bestätigen"), "noop")
end

function TestAdvertisingOfWantedSenders()
    local zap = "info@zap-hosting.com"
    assertEqual(filterKind(zap, "Neue Rechnung 1 vom 04.11.2026"), "noop")
    assertEqual(filterKind(zap, "Erinnerung: Umzug zu ZapX am 12.01.2027"), "noop")
    assertEqual(filterKind(zap, "Dein Server zieht am 12.01.2027 zu ZapX – neuer Preis ab dann"), "noop")
    assertEqual(filterKind(zap, "Wartungsarbeiten: Sicherheitsupdates"), "noop")
    assertEqual(filterKind(zap, "Achtung, Cloud Gameserver gesperrt!"), "noop")
    assertEqual(filterKind(zap, "🔥 Minecraft 26.4 ist da – jetzt auf ZapX"), "delete")
    assertEqual(filterKind(zap, "Minecraft 1.21.11 jetzt verfügbar"), "delete")
    assertEqual(filterKind(zap, "Black Friday Blitz Gutscheincodes: Gameserver"), "delete")
    assertEqual(filterKind(zap, "💸 Neue Einnahmequelle für Affiliates!"), "delete")
    assertEqual(filterKind("someone@example.com", "Minecraft 1.21.11 jetzt verfügbar"), "noop")
end

function TestMarketingSendersKeepTransactionalMail()
    assertEqual(filterKind("welcome@openrouter.ai", "Hello"), "delete")
    assertEqual(filterKind("invoice+statements@openrouter.ai", "Your receipt from OpenRouter"), "noop")
    assertEqual(filterKind("email@e.godaddy.com", "Hallo"), "delete")
    assertEqual(filterKind("renewals@godaddy.com", "Hallo"), "noop")
end

function SelectMailboxes()
    return onlyMailboxes
end




