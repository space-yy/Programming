#!/bin/bash

# Linux System Administration & Security Toolkit
# Samlar vanliga uppgifter inom Linux drift och säkerhet i en meny.

# Begränsar rättigheterna för nya filer till normalt 600 och kataloger till 700. Endast ägaren får åtkomst.
umask 077
# Anger var programmets filer sparas. $HOME innehåller användarens hemkatalog.
output_dir="$HOME/linux-toolkit"
# Kontrollerar att HOME inte är tom och att målkatalogen inte är en symbolisk länk.
# mkdir -p skapar katalogen vid behov, chmod 700 begränsar åtkomsten till ägaren.
# || betyder eller, ! negerar ett villkor eller en returkod.
if [ -z "$HOME" ] || [ -L "$output_dir" ] || ! mkdir -p -- "$output_dir" || ! chmod 700 -- "$output_dir"; then
    # >&2 skickar felmeddelandet till standardfel. exit 1 avslutar hela scriptet med en felkod.
    echo "Kunde inte skapa eller skydda programmets katalog." >&2
    exit 1
fi
# Anger sökvägen till aktivitetsloggen. Variabeln skapar inte själva filen.
log_file="$output_dir/activity.log"
# Kontrollerar att loggen inte är en symbolisk länk och att en befintlig logg är en vanlig fil.
# touch skapar filen vid behov, chmod 600 ger ägaren läs- och skrivrättighet. -w kontrollerar skrivåtkomst.
if [ -L "$log_file" ] || { [ -e "$log_file" ] && [ ! -f "$log_file" ]; } || ! touch -- "$log_file" || ! chmod 600 -- "$log_file" || [ ! -w "$log_file" ]; then
    echo "Kunde inte öppna aktivitetsloggen." >&2
    exit 1
fi

# Gör att en pipe returnerar en felkod om något av kommandona misslyckas, inte bara det sista.
set -o pipefail

# Kontrollerar om nödvändiga kommandon finns tillgängliga innan en funktion körs.
require_commands() {
    # local gör variabeln lokal för funktionen. "$@" innehåller alla argument som skickats till funktionen.
    local cmd
    for cmd in "$@"; do
        # command -v söker efter kommandot. >/dev/null 2>&1 döljer både vanlig utdata och felutdata.
        if ! command -v "$cmd" >/dev/null 2>&1; then
            echo "Kommandot $cmd saknas. Installera det för att använda funktionen." >&2
            # return 1 avslutar funktionen med en felkod, men avslutar inte hela scriptet.
            return 1
        fi
    done
}

# Sparar utförda åtgärder tillsammans med datum och tid i aktivitetsloggen.
log_action() {
    # $(...) kör date och hämtar resultatet. printf formaterar loggraden och >> lägger till den sist i filen.
    if ! printf '%s - %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1" >> "$log_file"; then
        echo "Kunde inte skriva till aktivitetsloggen." >&2
        return 1
    fi
}

# Tar emot ett åtgärdsnamn och ett funktionsnamn, kör funktionen och loggar resultatet.
run_action() {
    # $1 är första argumentet och $2 är andra argumentet. Variablerna används bara inom funktionen.
    local action="$1" function_name="$2"
    # Kör funktionen vars namn finns i function_name. Returkod 0 innebär att funktionen lyckades.
    if "$function_name"; then
        log_action "$action - lyckades"
    else
        echo "Åtgärden misslyckades eller gav ett ofullständigt resultat." >&2
        log_action "$action - misslyckades eller ofullständig"
        return 1
    fi
}

# Visar operativsystem, processor, minne och upptid. Samlar eventuella fel i statusvariabeln.
system_info() {
    # status börjar på 0 (lyckat). Om ett kommando misslyckas ändras status till 1 och övriga kontroller fortsätter.
    local status=0
    echo "--- Systeminformation ---"
    # Kontrollerar beroenden. || return 1 avbryter funktionen om något kommando saknas.
    require_commands uname grep lscpu free uptime || return 1
    # uname -a visar bland annat kärnversion, värdnamn och maskinarkitektur.
    uname -a || status=1
    # -r kontrollerar läsbehörighet. PRETTY_NAME innehåller distributionens läsbara namn.
    if [ -r /etc/os-release ]; then
        grep '^PRETTY_NAME=' /etc/os-release || status=1
    fi
    # LC_ALL=C ger standardiserade engelska rubriker. grep -E filtrerar fram antal CPU:er, modellnamn och arkitektur.
    LC_ALL=C lscpu | grep -E '^CPU\(s\):|^Model name:|^Architecture:' || status=1
    # free -h visar minnesanvändning i läsbara enheter och uptime visar upptid samt systemets belastning.
    free -h || status=1
    uptime || status=1
    # Returnerar den sammanlagda statusen till funktionen som anropade system_info.
    return "$status"
}

# Visar diskarnas användning och varnar vid minst 80 procent.
disk_info() {
    echo "--- Diskanvändning ---"
    require_commands df awk || return 1
    # df -h visar totalt, använt och tillgängligt utrymme för monterade filsystem i läsbara enheter.
    df -h || return 1
    # df -P ger ett standardiserat format. awk hoppar över rubrikraden (NR > 1) och läser procentvärdet i kolumn 5.
    # sub tar bort procenttecknet så att värdet kan jämföras numeriskt med 80.
    # Hämtar hela monteringspunkten från kolumn 6 och framåt, även om namnet innehåller mellanslag.
    LC_ALL=C df -P | awk 'NR > 1 && $5 ~ /^[0-9]+%$/ {
        usage=$5; sub(/%/, "", usage);
        if (usage+0 >= 80) {
            mount=$6; for (i=7; i<=NF; i++) mount=mount " " $i;
            print "VARNING: " mount " använder " $5
        }
    }'
}

# Visar tillgängliga användarkonton och vanliga administratörsgrupper.
user_info() {
    local group status=0 result
    require_commands getent cut who awk || return 1
    echo "--- Användarkonton ---"
    # getent passwd hämtar användarkonton. cut -d: delar vid kolon och -f1,3,7 väljer namn, UID och skal.
    getent passwd | cut -d: -f1,3,7 || status=1
    echo "--- Inloggade användare ---"
    # who visar användare med registrerade inloggningssessioner.
    who || status=1
    echo "--- Konton med UID 0 ---"
    # awk -F: använder kolon som avgränsare och visar namn på konton med UID 0 (rootbehörighet).
    getent passwd | awk -F: '$3 == 0 {print $1}' || status=1
    # Kontrollerar grupperna sudo och wheel, som ofta används för administratörsrättigheter på olika Linuxdistributioner.
    for group in sudo wheel; do
        getent group "$group"
        # $? innehåller returkoden från föregående kommando (getent).
        result=$?
        # Returkod 2 betyder att gruppen inte finns, vilket inte är ett fel här.
        if [ "$result" -ne 0 ] && [ "$result" -ne 2 ]; then
            status=1
        fi
    done
    echo "Obs: gruppmedlemskap visar inte alla möjliga sudo-rättigheter."
    return "$status"
}

# Visar nätverksgränssnitt, IP-adresser, routing, lyssnande portar och etablerade TCP-anslutningar.
network_info() {
    local status=0
    echo "--- Nätverksinformation ---"
    require_commands ip ss || return 1
    # ip -brief address visar gränssnitt och adresser i kortformat. ip route visar systemets IPv4-routingtabell.
    ip -brief address || status=1
    ip route || status=1
    echo "--- Lyssnande TCP- och UDP-portar ---"
    # -t visar TCP, -u UDP, -l lyssnande sockets och -n visar numeriska adresser och portnummer.
    ss -tuln || status=1
    echo "--- Etablerade TCP-anslutningar ---"
    # Filtrerar TCP-anslutningarna till tillståndet established, alltså etablerade anslutningar.
    ss -tn state established || status=1
    return "$status"
}

# Söker efter misslyckade SSH-inloggningar under det senaste dygnet.
security_logs() {
    local entries errors error_file status=0 result matches pattern
    echo "--- SSH-logganalys (senaste 24 timmarna) ---"
    require_commands journalctl mktemp cat rm grep awk sort uniq || return 1
    # mktemp skapar en unik temporär fil. Felutdata (2>) från journalctl sparas där, separat från SSH-händelserna.
    error_file=$(mktemp "$output_dir/.journal_errors_XXXXXX") || return 1
    # Läser loggar från SSH-tjänsten de senaste 24 timmarna. -u väljer tjänster och --no-pager undviker sidvisning.
    entries=$(LC_ALL=C journalctl --since '24 hours ago' -u ssh.service -u sshd.service --no-pager -o short-iso 2> "$error_file")
    # Sparar journalctls returkod innan andra kommandon körs och ändrar $?.
    result=$?
    # Läser in feltexten och tar sedan bort den temporära filen.
    errors=$(cat -- "$error_file")
    rm -f -- "$error_file"
    # Kontrollerar returkoden och feltexten, eftersom journalctl ibland returnerar 0 även om inga journalfiler kan läsas.
    if [ "$result" -ne 0 ] || [[ "$errors" == *'No journal files were found'* || "$errors" == *'No journal files were opened'* ]]; then
        echo "Kunde inte läsa SSH-journalen. Kontrollera journalen och behörigheten." >&2
        [ -z "$errors" ] || printf '%s\n' "$errors" >&2
        return 1
    fi
    # Om journalctl ger andra varningar visas dessa och status sätts till 1, eftersom resultatet kan vara ofullständigt.
    if [ -n "$errors" ]; then
        printf '%s\n' "$errors" >&2
        echo "Journalen gav varningar. Resultatet kan vara ofullständigt." >&2
        status=1
    fi
    # Reguljärt uttryck med flera alternativa mönster (|) som tyder på misslyckad autentisering.
    pattern='Failed password|Failed publickey|Invalid user|authentication failure'
    echo "--- Misslyckade SSH-inloggningar ---"
    # grep -E använder utökade reguljära uttryck och -i gör sökningen oberoende av stora och små bokstäver.
    matches=$(printf '%s\n' "$entries" | grep -Ei "$pattern")
    result=$?
    # grep returnerar 1 om ingen rad matchar, medan andra felkoder än 0 och 1 betyder att sökningen misslyckades.
    if [ "$result" -eq 1 ]; then
        echo "Inga matchande händelser i tillgängliga loggar."
        return "$status"
    elif [ "$result" -ne 0 ]; then
        echo "Kunde inte filtrera SSH-loggarna." >&2
        return 1
    fi
    printf '%s\n' "$matches"
    echo "--- Källadresser (antal matchande loggrader) ---"
    # awk går igenom varje fält och hämtar adressen efter from eller från rhost=.
    # sort grupperar lika adresser, uniq -c räknar förekomster och sort -nr sorterar från flest till minst.
    # Resultatet räknar matchande loggrader, inte nödvändigtvis unika inloggningsförsök.
    printf '%s\n' "$matches" | awk '{
        for (i=1; i<=NF; i++) {
            if ($i=="from" && i<NF) {print $(i+1); break}
            if ($i ~ /^rhost=./) {print substr($i,7); break}
        }
    }' | sort | uniq -c | sort -nr || status=1
    echo "Resultatet omfattar endast loggar som användaren får läsa."
    return "$status"
}

# Visar tjänster som för närvarande körs på Linuxsystem som använder systemd.
service_info() {
    echo "--- Aktiva tjänster ---"
    require_commands systemctl || return 1
    # systemctl filtrerar fram enheter av typen service som har tillståndet running.
    if ! systemctl list-units --type=service --state=running --no-pager; then
        echo "Kunde inte lista tjänster. Kontrollera att systemd körs och är tillgängligt." >&2
        return 1
    fi
}

# Säkerhetskopierar en vald katalog till en komprimerad tar-fil.
backup_files() {
    local source_dir source_path target_path backup_file
    require_commands realpath mktemp date tar dirname basename rm || return 1
    # read -r läser in sökvägen utan att tolka omvända snedstreck. IFS= bevarar inledande och avslutande blanksteg.
    IFS= read -r -p "Ange sökväg till katalogen: " source_dir || return 1
    # Ersätter ~ eller ~/ i användarens inmatning med hemkatalogen. ${source_dir:2} hämtar texten efter ~/ utan eval.
    case "$source_dir" in
        '~') source_dir="$HOME" ;;
        '~/'*) source_dir="$HOME/${source_dir:2}" ;;
    esac
    # -d kontrollerar om sökvägen pekar på en befintlig katalog.
    if [ ! -d "$source_dir" ]; then
        echo "Katalogen finns inte." >&2
        return 1
    fi
    # realpath omvandlar sökvägarna till absoluta sökvägar och löser symboliska länkar före jämförelsen.
    source_path=$(realpath -- "$source_dir") || return 1
    target_path=$(realpath -- "$output_dir") || return 1
    # Förhindrar backup av rotkatalogen, backupdestinationen eller en katalog som innehåller destinationen.
    # Annars kan arkivet hamna bland filerna som håller på att säkerhetskopieras.
    if [[ "$source_path" == / || "$target_path/" == "$source_path/"* ]]; then
        echo "Välj en katalog som inte innehåller backupdestinationen." >&2
        return 1
    fi
    # Skapar ett unikt filnamn med datum, tid och slumpmässiga tecken för att undvika att tidigare backuper skrivs över.
    backup_file=$(mktemp "$output_dir/backup_$(date +%Y%m%d_%H%M%S)_XXXXXX.tar.gz") || return 1
    # -c skapar arkivet, -z komprimerar med gzip och -f anger arkivets filnamn.
    # -C byter arbetskatalog för tar, så att arkivet inte innehåller hela den absoluta sökvägen.
    if tar -czf "$backup_file" -C "$(dirname -- "$source_path")" -- "$(basename -- "$source_path")"; then
        echo "Backup sparad: $backup_file"
    else
        # Tar bort det ofullständiga arkivet om tar misslyckas. -f förhindrar att rm frågar om bekräftelse.
        rm -f -- "$backup_file"
        echo "Backup misslyckades." >&2
        return 1
    fi
}

# Samlar information från funktionerna i en rapportfil.
create_report() {
    local report_file report_status=0 section
    # -a deklarerar en array som senare lagrar returkoderna från rapportens pipe.
    local -a pipe_status
    require_commands mktemp date cat rm || return 1
    # Skapar en unik rapportfil med datum och tid i filnamnet.
    report_file=$(mktemp "$output_dir/report_$(date +%Y%m%d_%H%M%S)_XXXXXX.txt") || return 1
    # 2>&1 kombinerar standardutdata och felutdata, som skickas via en pipe till cat och sparas i rapporten.
    # Kör informationsfunktionerna i turordning och markerar de delar som misslyckas, utan att avbryta hela rapporten.
    {
        # date -R hämtar datum och tid i RFC 2822-format.
        echo "Systemrapport - $(date -R)"
        for section in system_info disk_info user_info network_info service_info security_logs; do
            if ! "$section"; then
                echo "OFULLSTÄNDIG DEL: $section"
                report_status=1
            fi
            echo
        done
        # Markerar rapporten som komplett endast om samtliga informationsfunktioner har lyckats.
        if [ "$report_status" -eq 0 ]; then
            echo "Rapportstatus: komplett"
        else
            echo "Rapportstatus: ofullständig"
        fi
        # Avslutar den delprocess som skapar rapportens innehåll med den sammanlagda statusen.
        exit "$report_status"
    } 2>&1 | cat > "$report_file"
    # PIPESTATUS innehåller returkoden från varje del av föregående pipe.
    # Index 0 gäller rapportens kodblock och index 1 gäller cat som skriver rapportfilen.
    pipe_status=("${PIPESTATUS[@]}")
    # Om cat inte kunde skriva rapporten tas den ofullständiga filen bort.
    if [ "${pipe_status[1]}" -ne 0 ]; then
        rm -f -- "$report_file"
        echo "Kunde inte skriva rapporten." >&2
        return 1
    fi
    echo "Rapport sparad: $report_file"
    # Om informationsinsamlingen misslyckades behålls rapporten, men funktionen returnerar en felkod.
    if [ "${pipe_status[0]}" -ne 0 ]; then
        echo "Rapporten är ofullständig. Läs rapporten för detaljer." >&2
        return 1
    fi
}

# while true upprepar menyn tills användaren väljer 0 eller tills ingen mer indata finns.
while true; do
    echo
    echo "========================================"
    echo " Linux System Administration Toolkit"
    echo "========================================"
    echo "1. Systeminformation"
    echo "2. Diskanvändning"
    echo "3. Användarhantering"
    echo "4. Nätverksinformation"
    echo "5. Analysera SSH-loggar"
    echo "6. Aktiva tjänster"
    echo "7. Säkerhetskopiera katalog"
    echo "8. Generera systemrapport"
    echo "0. Avsluta"
    # Läser användarens menyval. Om inmatningen tar slut (EOF) loggas avslutet och loopen bryts.
    if ! IFS= read -r -p "Ange ditt val: " choice; then
        log_action "Program avslutat (ingen mer indata)"
        break
    fi
    # case jämför användarens val med alternativen. run_action kör och loggar vald funktion.
    # * fångar upp alla ogiltiga val. break avslutar while-loopen och esac avslutar case-satsen.
    case "$choice" in
        1) run_action "Systeminformation" system_info ;;
        2) run_action "Diskanvändning" disk_info ;;
        3) run_action "Användarhantering" user_info ;;
        4) run_action "Nätverksinformation" network_info ;;
        5) run_action "SSH-logganalys" security_logs ;;
        6) run_action "Aktiva tjänster" service_info ;;
        7) run_action "Backup" backup_files ;;
        8) run_action "Systemrapport" create_report ;;
        0) log_action "Program avslutat"; break ;;
        *) echo "Ogiltigt val. Försök igen." ;;
    esac
done
