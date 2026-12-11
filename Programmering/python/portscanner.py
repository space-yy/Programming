#!/usr/bin/env python3
# OBS: Skanna endast nätverk som tillhör dig eller som du har tillstånd att skanna.
#
# Så använder du portscannern:
#
# Har skrivit en help feature för att vissa alla tillgängliga argument:
# python portscanner.py --help
#
# Skanna en enskild IP-adress (port 1 till 1024):
# python portscanner.py 127.0.0.1 --ports 1-1024
#
# Skanna ett helt subnät i ditt labb med utvalda portar:
# python portscanner.py 192.168.1.0/24 --ports 22,80,443,445
#
# CSV-rapporten skapas automatiskt. Ange ett eget rapportnamn med --output:
# python portscanner.py 127.0.0.1 --ports 1-1024 --output min_skanning
#
# Resultatet sparas som scan_results.csv om inget annat namn anges.
# Befintliga rapporter skrivs inte över, använd --output för ett nytt namn på rapporten.
# 
# Anpassa antal trådar och timeout (i sekunder):
# python portscanner.py 127.0.0.1 --ports 1-1024 --threads 32 --timeout 0.5
# 
# THREADS (trådar):
# Varje tråd utför ett anslutningsförsök i taget och hämtar sedan nästa
# uppgift från kön. Med 32 trådar kan upp till 32 försök pågå samtidigt.
# Detta är effektivt eftersom en tråd kan vänta på nätverkssvar medan
# andra trådar arbetar. Fler trådar kan dock belasta nätverk och målsystem.
# Standard är 16 trådar; tillåtet intervall är 1–64.
#
# TIMEOUT (väntetid):
# Anger hur länge ett enskilt TCP-anslutningsförsök får vänta (sekunder).
# En öppen port ger normalt ett lyckat svar innan timeout uppnås.
# En stängd port nekar ofta anslutningen direkt. En brandvägg kan däremot
# ignorera trafiken så att programmet måste vänta tills timeout uppnås.
# För låg timeout kan missa öppna portar; för hög timeout ökar väntetiden.
# Ett misslyckat försök betyder inte säkert att porten är stängd.
# Standard är 1 sekund; tillåtet intervall är 0,1–10 sekunder.



"""TCP-portscanner för IP-adresser och subnät."""

import argparse
import csv
import ipaddress
import queue
import socket
import threading
import time
from pathlib import Path


MAX_HOSTS = 256
MAX_CHECKS = 100_000

# För att man ska kunna skanna både enskilda ip-adresser och hela subnät med stöd för IPv4 och IPv6. 
# Valde jag att utesluta IPv6-adresser med zon-ID eftersom dessa
# kräver hantering av specifika nätverksgränssnitt. Genom att kontrollera om det finns en inmatning som innehåller "/" kan jag skilja
# mellan en enskild ip-adress och ett nätverk angivet i CIDR-format.
# ip_address validerar ip-adressen medan ip_network tolkar ip-adressen och CIDR-prefixet för att identifiera subnätet.
# Jag använder strict=False för att även acceptera värdadresser med nätverksprefix och automatiskt identifiera nätverksadressen.
# Jag begränsar antalet adresser för att undvika för stora skanningar.
# Slutligen returnerar jag subnätets användbara värdadresser i en lista.

def parse_targets(target):
    if "%" in target:
        raise ValueError("IPv6-adresser med zon-ID kan ej skannas.")
    if "/" not in target:
        return [ipaddress.ip_address(target)]

    network = ipaddress.ip_network(target, strict=False)
    if network.num_addresses > MAX_HOSTS:
        raise ValueError(f"Välj ett subnät med högst {MAX_HOSTS} adresser.")
    return list(network.hosts())


# Tanken med denna funktion är att användaren ska kunna ange både enskilda
# portar och flera portar, exempelvis 22,80,443,8000-8010. Jag använder set för att undvika dubbletter så att samma port inte skannas
# flera gånger. Genom split delar jag upp inmatningen vid kommatecken och
# bindestreck för att få fram enskilda portar samt start och slutportar.
# Därefter omvandlar jag värdena till heltal och kontrollerar att de ligger
# inom det giltiga portintervallet 1–65535 samt att startporten inte är större än slutporten. Jag använder range med end + 1 eftersom range
# inte inkluderar slutvärdet. Slutligen sorterar jag portarna i stigande ordning och returnerar dem som en lista.

def parse_ports(value):
    ports = set()
    for part in value.split(","):
        bounds = part.strip().split("-")
        if len(bounds) not in (1, 2):
            raise ValueError("Ogiltigt portintervall.")
        start = int(bounds[0])
        end = int(bounds[-1])
        if not 1 <= start <= end <= 65535:
            raise ValueError("Portar måste ligga mellan 1 och 65535.")
        ports.update(range(start, end + 1))
    return sorted(ports)


# Denna funktion är att kontrollera om en TCP-port är öppen
# genom att försöka skapa en anslutning till den.
# Eftersom jag vill stödja både IPv4 och IPv6 väljer jag adressfamilj
# och destinationsformat beroende på vilken ip-version som används.
# Jag använder SOCK_STREAM eftersom skanningen baseras på TCP.
# Genom att använda with stängs socketen automatiskt efter varje försök.
# Jag valde att lägga till timeout för att undvika att programmet väntar för länge
# på portar som exempelvis filtreras av en brandvägg.
# connect_ex returnerar 0 om anslutningen lyckas. Vid ett misslyckat
# anslutningsförsök returnerar jag None, eftersom porten inte kunnat
# identifieras som öppen.
# Om porten är öppen försöker jag identifiera ett förmodat tjänstenamn
# genom operativsystemets portregister. Detta är inte en verifiering
# av vilken tjänst som faktiskt körs på porten.
# Slutligen returnerar jag ip-adress, portnummer, protokoll och tjänstenamn.

def check_port(address, port, timeout):
    family = socket.AF_INET if address.version == 4 else socket.AF_INET6
    destination = (str(address), port) if address.version == 4 else (str(address), port, 0, 0)

    try:
        with socket.socket(family, socket.SOCK_STREAM) as connection:
            connection.settimeout(timeout)
            if connection.connect_ex(destination) != 0:
                return None
    except OSError:
        return None

    try:
        service = socket.getservbyport(port, "tcp")
    except OSError:
        service = "unknown"
    return (str(address), port, "tcp", service)


# Inspiration tagen från nmap ville jag också kunna effektivisera skanningen genom
# multithreading istället för att en port i taget ska skannas,
# vilket hade gjort att skanningen tagit betydligt längre tid.
# Genom multithreading kan flera anslutningsförsök pågå samtidigt, vilket minskar den totala skanningstiden.

# Jag kontrollerar först antalet anslutningsförsök, antal trådar och
# timeout för att undvika orimligt stora skanningar och resursbelastning.
# Jag använder queue.Queue för att skapa en trådsäker arbetskö där
# varje uppgift består av en ip-adress och ett portnummer.
# Varje tråd hämtar en uppgift från kön, kontrollerar porten med
# check_port och fortsätter sedan med nästa uppgift.
# Resultaten sparas i en gemensam lista. Eftersom flera trådar arbetar
# samtidigt använder jag threading.Lock för att skydda listan vid samtidig åtkomst.
# Jag använder threading.Event för att kunna signalera till samtliga
# trådar att sluta hämta nya uppgifter om användaren avbryter med Ctrl+C.
# Genom min() undviker jag att skapa fler trådar än antalet uppgifter.
# start() startar trådarna medan join() gör att huvudprogrammet väntar
# tills samtliga trådar har avslutat sitt arbete.
# Slutligen sorterar jag resultaten numeriskt efter ip-version, ip-adress och portnummer innan de returneras.

def scan(targets, ports, workers, timeout):
    if len(targets) * len(ports) > MAX_CHECKS:
        raise ValueError(f"Högst {MAX_CHECKS} anslutningsförsök per körning.")
    if not 1 <= workers <= 64 or not 0.1 <= timeout <= 10:
        raise ValueError("Ange 1–64 trådar och timeout mellan 0,1 och 10 sekunder.")

    jobs = queue.Queue()
    for address in targets:
        for port in ports:
            jobs.put((address, port))

    results = []
    lock = threading.Lock()
    stop = threading.Event()

    def worker():
        while not stop.is_set():
            try:
                address, port = jobs.get_nowait()
            except queue.Empty:
                break
            result = check_port(address, port, timeout)
            if result is not None:
                with lock:
                    results.append(result)

    threads = [threading.Thread(target=worker, daemon=True)
               for _ in range(min(workers, jobs.qsize()))]

    try:
        for thread in threads:
            thread.start()
        for thread in threads:
            thread.join()
    except KeyboardInterrupt:
        stop.set()
        raise

    return sorted(results, key=lambda row: (ipaddress.ip_address(row[0]).version,
                                            int(ipaddress.ip_address(row[0])), row[1]))

# För att nvändaren ska kunna spara resulat skrev jag en funktion som skapar och sparar skannings resulatet i en csv fil.
# Jag väljer CSV-format eftersom det är enkelt att läsa och importera.
# Jag använder öppningsläget "x" istället för "w" för att förhindra att tidigare skanningsrapporter skrivs över.
# Med newline="" förhindrar extra tomma rader i Windows och genom writerow skapar jag kolumnrubrikerna och med writerows
# skriver jag samtliga skanningsresultat till csv-filen.

def export_csv(results, path):
    with path.open("x", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(["IP address", "Port", "Protocol", "Service"])
        writer.writerows(results)


# I huvudfunktionen sätter jag samman programmets alla funktioner och hantera användarens inmatning från terminalen.
# Jag använder argparse för att kunna ange ip-adress, portar, antal
# trådar, timeout och rapportnamn direkt som kommandoradsargument,
# ungefär som man gör med andra nätverksverktyg såsom Nmap.
# argparse gör det även möjligt att automatiskt generera en hjälpmeny.
# Jag anger standardvärden för de argument som användaren inte nödvändigtvis behöver specificera vid varje skanning.
# Därefter anropar jag parse_targets och parse_ports för att validera
# och bearbeta användarens inmatning innan skanningen påbörjas.
# Jag kontrollerar även att programmets begränsningar följs och att en befintlig CSV-rapport inte riskerar att skrivas över.
# Jag använder perf_counter för att mäta skanningens tidsåtgång
# oberoende av eventuella förändringar i systemklockan.
# När skanningen är klar presenterars resultatet i terminalen och kör export_csv för att spara resultatet i en rapport.

# Jag använder try och except för att hantera fel på ett kontrollerat
# sätt och undvika att programmet avslutas med onödiga felutskrifter.
# Returvärdet 0 innebär att programmet avslutats framgångsrikt,
# 1 innebär att ett fel uppstått och 130 används vid avbruten körning.

def main():
    parser = argparse.ArgumentParser(description="TCP-portscanner för IP-adresser och CIDR-subnät.")
    parser.add_argument("target", help="IP-adress eller subnät, exempelvis 127.0.0.1 eller 192.168.1.0/28")
    parser.add_argument("--ports", default="22,80,443,445,3389,8080", help="Portar eller intervall, exempelvis 1-1024")
    parser.add_argument("--threads", type=int, default=16, help="Antal trådar (1–64)")
    parser.add_argument("--timeout", type=float, default=1.0, help="Timeout i sekunder (0,1–10)")
    parser.add_argument("--output", type=Path, default=Path("scan_results"), help="Rapportens sökväg utan filändelse")
    args = parser.parse_args()

    try:
        targets = parse_targets(args.target)
        ports = parse_ports(args.ports)
        total = len(targets) * len(ports)

        if total > MAX_CHECKS:
            raise ValueError(f"Högst {MAX_CHECKS} anslutningsförsök per körning.")
        if not 1 <= args.threads <= 64 or not 0.1 <= args.timeout <= 10:
            raise ValueError("Ange 1–64 trådar och timeout mellan 0,1 och 10 sekunder.")

        path = Path(f"{args.output}.csv")
        if path.exists():
            raise ValueError(f"Rapporten finns redan: {path}. Välj ett nytt namn med --output.")

        print(f"Mål: {args.target} | Adresser: {len(targets)} | Portar per adress: {len(ports)}")
        print(f"Totalt antal anslutningsförsök: {total}")

        start = time.perf_counter()
        results = scan(targets, ports, args.threads, args.timeout)
        elapsed = time.perf_counter() - start

        for address, port, protocol, service in results:
            print(f"{address}  {port}/{protocol}  ÖPPEN  ({service})")

        print(f"Öppna portar: {len(results)} | Tid: {elapsed:.2f} sekunder")

        export_csv(results, path)
        print(f"CSV-rapport: {path}")
        return 0

    except (ValueError, OSError) as error:
        print(f"Fel: {error}")
        return 1
    except (KeyboardInterrupt, EOFError):
        print("\nSkanningen avbröts.")
        return 130


if __name__ == "__main__":
    raise SystemExit(main())
