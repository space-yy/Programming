# Detta programmet samlar in nätverksinformation om datorn och kan spara informationen i en textfil för vidare felsökning.

# Använder Join-Path tillsammans med $HOME för att rapporten ska sparas i användarens hemkatalog oavsett vilken dator programmet körs på.
# Get-Date för att få med datum och tid i filnamnet. GUID skapar ett unikt ID så att rapporterna inte får samma namn. ToString('N') tar bort bindestrecken från ID:t.
$report = Join-Path $HOME ('network-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [guid]::NewGuid().ToString('N') + '.txt')

# Istället för att skriva kod för rapporteringen efter varje kommando
# skapar jag en funktion som jag kan återanvända längre ner i programmet.
function Write-Section {

    # param används för att definiera vilka argument funktionen tar emot. string = text, scriptblock = ett block med kod som kan köras.
    param([string]$Title, [scriptblock]$Command)

    # `n skapar en ny rad. Tee-Object skriver både till terminalen och till rapportfilen.
    # Append för att inte skriva över det som redan finns i filen.
    "`n--- $Title ---" | Tee-Object -FilePath $report -Append

    try {
        # & används för att köra kommandot som finns i $Command. Out-String omvandlar resultatet till text.
        # Width 200 för att informationen inte ska klippas i rapporten.
        & $Command | Out-String -Width 200 | Tee-Object -FilePath $report -Append
    } catch {
        # Om kommandot misslyckas vill jag att programmet fortsätter
        # men att felmeddelandet också sparas i rapporten. $_ innehåller det aktuella felobjektet.
        "Fel: $($_.Exception.Message)" | Tee-Object -FilePath $report -Append
    }
}


# Hämtar datorns IP-adresser, både IPv4 och IPv6.
# Select-Object för att endast få ut den information jag är intresserad av. InterfaceAlias = nätverksgränssnittets namn. AddressFamily = vilken IP-version som används.
# ErrorAction Stop behövs för att try/catch ska kunna fånga upp fel.
Write-Section 'IP-adresser' { Get-NetIPAddress -ErrorAction Stop | Select-Object InterfaceAlias, IPAddress, AddressFamily }

# Vill även kunna se vilka nätverkskort som finns på datorn,
# om de är aktiva och vilken länkhastighet de har.
# LinkSpeed är inte samma sak som datorns faktiska internethastighet.
Write-Section 'Nätverkskort' { Get-NetAdapter -ErrorAction Stop | Select-Object Name, Status, LinkSpeed }


# Get-NetTCPConnection hämtar datorns TCP-anslutningar.
# Använder Where-Object för att filtrera informationen.
# -eq betyder equal, dvs. att värdena ska vara lika.
# Established innebär att en TCP-anslutning har upprättats.
# Vill kunna se vilken IP-adress och port datorn kommunicerar med. Local = den egna datorn, Remote = motparten.
Write-Section 'TCP-anslutningar' { Get-NetTCPConnection -ErrorAction Stop | Where-Object State -eq 'Established' | Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, State }

# Använder samma kommando som ovan men filtrerar på Listen istället.
# Listen innebär att en process lyssnar efter inkommande anslutningar.
# OwningProcess ger mig processens PID så att jag vid behov kan använda Get-Process för att se vilket program som använder porten.
# Att en port lyssnar betyder inte att den är åtkomlig utifrån, då exempelvis brandväggen kan blockera trafiken.
Write-Section 'Lyssnande TCP-portar' { Get-NetTCPConnection -ErrorAction Stop | Where-Object State -eq 'Listen' | Select-Object LocalAddress, LocalPort, OwningProcess }


# Vill även ge användaren möjligheten att testa kommunikationen till en annan enhet eller domän.
# Read-Host tar emot användarens inmatning som sparas i $target.
$target = Read-Host 'Ange en värd, exempelvis example.com'


# Kontroll på att användaren faktiskt har skrivit in något innan programmet utför några testerna.
if ($target) {
    # Test-Connection fungerar ungefär som ping och använder ICMP.
    # ComputerName anger vilken värd som ska testas. Count 2 för att endast skicka två pingförfrågningar.
    # Inget svar behöver inte betyda att enheten är offline, eftersom ICMP kan vara blockerat.
    Write-Section 'Anslutningstest' { Test-Connection -ComputerName $target -Count 2 -ErrorAction Stop }

    # Resolve-DnsName för att göra en DNS-uppslagning och bland annat få fram vilken IP-adress ett domännamn pekar på. Användbart vid felsökning av DNS-problem.
    Write-Section 'DNS-uppslagning' { Resolve-DnsName -Name $target -ErrorAction Stop }

} else {
    # Hoppar över anslutningstestet och DNS om inget värde angavs.
    Write-Host 'Ingen värd angavs.'
}

# Skriver ut sökvägen så att användaren vet var rapporten sparats.
Write-Host "Rapport: $report"