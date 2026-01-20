# Obiettivo del progetto
Producendo birra fatta in casa vogliamo testare differenti metodi di fermentazione, in entrambi il controllo della temperatura è importante: bassa fermentaizione tra i 6 e i 9 gradi; alta fermentaizone tra i 12 e i 23 gradi.
Un ulteriore aspetto di questo tipo di fermentazioni è che nel periodo può essere utile far variare la temperatura al fine di poter controllare al meglio la fermentazione, un po come si fa nei forni della cottura delle ceramiche.
Per poter sperimentare queste differenti metodologie abbiamo a disposizione un congelatore a pozzetto ma che non ha le caratteristiche da noi desiderate poiché ha una temperatura di funzionamento ben al di sotto delle temeprature da noi richeiste.

L'obiettivo è quello di implementare un sistema di controllo di base che permette di leggere la temperatura nel congelatore e sulla base di questa temperatura attivare il congelatore e disattivarlo.

# scelta dell'HW
Per implementare questo sistema ho pensato di utilizzare un raspberry pi zero 2 con un sensore di temperatura ds18b20 già cablato ed impermeabile e un interruttore smart SONOFF MINI R4.
Si è optato per questa scelta sulle seguenti supposizioni:
+ raspberry pi zero 2 w 
    - dispositivo riutilizzabile per altri progetti
    - sistema di connessione bluetooth e wifi 
    - relativamente economico (25€ dispositivo e case)
    - (da verificare) possibilità di connessione con hotspot del interruttore smart
+ sensore
    - modello provvisto di manuale per il collegamento a raspberry
    - già cablato ed impermeabile
+ interruttore smart:
    - resistente alle potenze elettiche tipiche di un congelatore 
    - disponibili api per il controllo da dispositivo terzo
    - Connesisone Wifi 

Tra le altre opzioni viste figurava sempre un micro controllore solo che connesso ai classici relè per prototipazione, non si è optato per questo sistema data la poca stabilità ad alti carichi e per una questione di sicurezza. Un ulteriore aspetto che va considerto: il luogo in questione non è provvisto di connessione wifi quindi per evitare di aggiungere costi di router e connettori vari si vuole fare un primo tentativo di metterin connessione il microcontrollore con l'interruttore smart

# Cablaggio HW
Il cablaggio del sensore e del interruttore smart
## Sensore
![sensori](./immagini/connessione_sensori.png)
Pin DS18B20   >   Pin Raspberry Pi  
GND           >   GND [pin 4] Filo nero  
DATA          >   GPIO4 [pin 7] Filo blu  
VCC           >   3V3 [pin 17] Filo rosso  
NOTA: La resistenza Pull up da 4.7kΩ è collegata tra l' OUT PIN e il pin
3V3.

Per la connessione di sensori multipli abbiamo la seguente configurazione:
![sensori_multipli](./immagini/connessione_multipla_sensori.png)

In questa immagine abbiamo la connessione di un sensore ancora da isolare
![sensore_connesso](./immagini/photo_2025-10-28_11-01-01.jpg)

## Interruttore smart
Come interruttore smart si è optato per il sonoff mini r4, disponibile di connessione wifi e controllabile da remoto.
L'ho cablato non nella presa ma su dei cavi con adattatore cosi da essere flessibili nei test.
![cablaggio_interruttore](./immagini/photo_2025-10-28_11-01-46.jpg) 


# Software 
Come software si è optato il SO raspberry PI OS (64 bit) basato su debian bookworm.

## Funzionalità del software da sviluppare
Le funzionalità da implementare sono:
+ connessione e salvataggio dei dati di temperatura provenienti dal sensore
+ attivazione / deattivazione del interruttore smart
+ settaggio della temperatura di interesse da tenere per tutto il periodo della fermentazione
+ programmazione della temperatura nel periodo di fermentazione ed eventualmente rifermentazione in bottiglia
+ visualizzazione dell'andamento della temperatura nel tempo della fermentazione e grafico della delle temperature programmate
+ cambio algoritmo del controllo della temperatura


## Abilitazione interfaccia raspberry per GPIO
Il sensore di  temperatura è collegato alla porta GPIO4 dell' interfaccia One-Wire, per abilitare quest interfaccia da terminale possiamo:
1. da SO Raspberry: 
    - sudo raspi-config
    - interfacing Option
    - 1-Wire
    - yes 
    - reboot
1. altri SO:
    - sudo nano /boot/config.txt (/boot/firmware/config.txt)
    - aggiungere riga:  
        - GPIO4: dtoverlay=w1-gpio
        - GPIOn:  dtoverlay=w1-gpio,gpiopin=n
    - reboot

Una volta riavviato seguendo il primo setting possiamo accedere al valore della temperatura secondo i seguenti comandi:
+ sudo modprobe w1-gpio
+ sudo modprobe w1-therm
+ cd /sys/bus/w1/devices/
+ comando: ls -> verifica del codice del sensore (es. 28-7285b3116461)
+ stampa a video con il comando: cat w1_slave
+ es output:
    ``` 
    9e 01 ff ff 7f ff ff ff 89 : crc=89 YES
    9e 01 ff ff 7f ff ff ff 89 t=25875
    ```
    t rappresenta la temperatura letta

## Codice Python di esempio
Definizione della classe: 
```py
import os
import glob
import time

class DS18B20:

    def __init__(self):
        os.system('modprobe w1-gpio')
        os.system('modprobe w1-therm')
        base_dir = '/sys/bus/w1/devices/'
        device_folder = glob.glob(base_dir + '28*')
        self._count_devices = len(device_folder)
        self._devices = list()
        i = 0
        while i < self._count_devices:
            self._devices.append(device_folder[i] + '/w1_slave')
            i += 1

    def device_names(self):
        names = list()
        for i in range(self._count_devices):
            names.append(self._devices[i])
            temp = names[i][20:35]
            names[i] = temp
        return names

    def _read_temp(self, index):
        f = open(self._devices[index], 'r')
        lines = f.readlines()
        f.close()
        return lines

    def tempC(self, index = 0):
        lines = self._read_temp(index)
        retries = 5
        while (lines[0].strip()[-3:] != 'YES') and (retries > 0):
            time.sleep(0.1)
            lines = self._read_temp(index)
            retries -= 1
        if retries == 0:
            return 998
        equals_pos = lines[1].find('t=')
        if equals_pos != -1:
            temp = lines[1][equals_pos + 2:]
            return float(temp) / 1000
        else:
            return 999 # error

    def device_count(self):
        return self._count_devices

```
Main script:
```py
import time
from DS18B20classFile import DS18B20

degree_sign = u'\xb0' # degree sign
devices = DS18B20()
count = devices.device_count()
names = devices.device_names()
print('[press ctrl+c to end the script]')

try: # Main program loop
    while True:
        i = 0
        print('\nReading temperature, number of sensors: {}'.format(count))
        while i < count:
            container = devices.tempC(i)
            print('{}. Temp: {:.3f}{}C, {:.3f}{}F of the device {}'.format(i+1, 
                    container, 
                    degree_sign,
                    container * 9.0 / 5.0 + 32.0, 
                    degree_sign,
                    names[i])
                )
            i = i + 1
        time.sleep(1)
# Scavenging work after the end of the program
except KeyboardInterrupt:
    print('Script end!')
```



# configurazione hotspot raspberry
La configurazione dell'hotspot non è complessa ma vanno specificati alcuni passaggi per evitare di incorrere in problematiche successivamente:
+ componenti ulteriori da acquistare: la raspberry ha a disposizione un unica antenna wifi, se questa è dedicata all'hotspot non si ha a disposizione la connessione ad internet quindi è consigliato acquistare un dongle wifi, compatibile con sistemi linux, per avere la possibilità di un ulteriore connessione per il web (nel mio caso specifico non ho aggiunto il dongle)
+ Configurazione del raspberry:
    + inserire un hostname per la connessione al dispositivo in SSH quando si attiverà successivamente l'hostspot
    + abilitare l'SSH
    + abilitare la password di autenticazione quando ci si connette in SSH
    + configurazione della connessione wifi automatica

Avviato il dispositivo dopo la configurazione:
+ connettersi in SSH username@hostname.local
+ elenco dei dispositivi di rete: `nmcli device`
+ impostare l'hotspot sul dispositivo di rete scelto: `sudo nmcli device wifi hotspot ssid <hotspot name> password <hotspot password> ifname wlan0`  
    la password segue lo standard PSW WPA cioè tra gli 8 e i 16 caratteri
+ otteniamo l'uuid della connessione settata ad hotspot: `nmcli connection`
+ visualizziamo le impostazioni della connessione hotspot: `nmcli connection show hostspot-uuid`
+ controlliamo due parametri: 
    ```
    connection.autoconnect:                 no
    connection.autoconnect-priority:        0
    ```
+ modifichiamo i parameti affinche l'hotspot si attivi all'accenzione del dispositivo con priorità alta:  
`sudo nmcli connection modify <hotspot UUID> connection.autoconnect yes connection.autoconnect-priority 100`

**NB accedendo in ssh è possibile avere la lista degli ip connessi all'hotspot trmiate il comando `arp -a`**

+ il resto della guida è disponibile al seguente link [link](https://www.raspberrypi.com/tutorials/host-a-hotel-wifi-hotspot/) per connettesi alla rete con la connessione nel caso del dongle wifi

# gestione dell'interruttore smart dal raspberry
Approfondendo l'interconnessione con l'interruttore smart ho scoperto che il dispositivo in questione non è gestibile solo in locale se questo non viene connesso al servizio cloud dell'azienda, dopo aver approfondito la questione ho trovato una liberia python per poter gestire questa connessione tramite il raspberry [liberia](https://github.com/lucien2k/sonoff-python/tree/master). Leggendo la documentazione e la classe dedicata ho visto che c'è bisogno della connessione ad internet al fine di poter ottenere i codici di autenticaizione per poter controllare l'interruttore. Non avendo implementato la seconda antenna ho optato per un altra opzione cioè quella di fleshare un altro firmware sull'interruttore smart al fine di permettere una gestione in lan semplificata.

Il firmware in questione è :
+ [tasmota](https://tasmota.github.io/docs/)   
+ [guida](https://digiblur.com/wiki/devices/relays/sonoff-mini-r4/)
+ [video](https://youtu.be/vHS5FtkzsXQ?si=_1Gl__xH3y62R2fe)   
+ [installazione](https://tasmota.github.io/install/)  

Osservazioni sul processo:
+ saldare i pin è molto complesso e si rovinano facilmente, per poter saldare i connettori ho utilizzato questa procedura:
    - ho rimosso la guaina dei cavi da saldare molto corti in modo da non creare corto circuiti (1mm)
    - ho passato il flussante sui capi dei cavi scoperti e ho messo una piccola quantità di stagno
    - ho passato il flussante sui pin della scheda e ho impostato la temperatura del saldatore a 250°
    - ho messo una sostanziosa quantità di stagno sulla punta del saldatore in modo che non cadesse se mettessi il saldatore in verticale 
    - poggiando la punta del saldatore sulla piazzola ho aspettato qualche secondo che si riscaldasse il flussante e ho picchiettato leggermente la punta del saldatore sulla piazzola aiutandomi anche con il filo di stagno
    - inizialmente si è formata una piccola pallina di stagno che continuando a picchettare è aumentata
    - una volta che si è formata una pallina grande la metà della piazzola ho iniziato il collegamento con il cavo
    - ulteriori osservazioni: non lesinate con il flussante e se vedete che si sta scurendo passate altro flussante, per vedere al meglio le piazzole ho utilizzato degli ochiali con delle lenti x3.5
+ una volta saldati i cavi, ho effettuato il collegamento con il connettore CH340G:
    - GND -> GND
    - VCC(3.3V) -> U2
    - RX -> TX
    - TX -> RX
+ prima di collegare il dispotivivo va premuto il pulsante della wifi e tenuto premuto fino a che non effettuiamo il collegamento con l'USB. Questa operazione serve per mettere in modalità boot l'esp32 presente sul dispositivo
+ Per Linux prima di poter effettuare il flash del dispositivo bisonga dare i permessi di accesso al dispositivo con il comando: `sudo chmod a+rw /dev/ttyUSB1` ttyUSB dipende dal codice che il SO riconosce il dispositivo, possiamo leggerlo quando andiamo a provare la connessione del dispositivo dalla GUI web. **NB l'installazione tramite GUI web va fatta tramite chrome su firefox non viene avviata**
+ L'operazione dura circa 2 minuti e una volta completata non è detto che l'interruttore si avvi regolarmente. Prima di dissaldare i cavi connettere l'interruttore in corrente e verificate che sia presente una connessione wifi con il nome tasmota.


La configurazione del dispositivo segue i seguenti passaggi:
+ una volta installato il sistema e alimentato tramite una presa collagata al dispositivo accediamo alla wifi tasmota
+ all'accesso della wifi potete attendere il messaggio sul browser per le impostazioni di rete o in alternativa potete utilizzare l'indirizzo 192.168.4.1
+ inserire i parametri della rete alla quale volete accedere, nel nostro caso l'hotspot del raspberry, attendere il test della connessione, una volta completato comparirà a video l'ip del dispositivo alla quale dovete accedere per andare nelle impostazioni dell'interruttore
+ il primo settaggio sono le GPIO collegati ad input ed output del dispositivo:
    - GPIO00 	Button 1 
    - GPIO19 	LedLink_i 
    - GPIO26 	Relay 1
    - GPIO27 	Switch 1 
+ il secondo settaggio prevede l'interazione dei vari pin delle GPIO, andiamo in other e impostiamo il template: `{"NAME":"Sonoff MINIR4","GPIO":[32,0,0,0,0,0,0,0,0,0,0,0,0,0,0,576,0,0,0,0,0,0,224,160,0,0,0,0,0,0,0,0,0,0,0,0],"FLAG":0,"BASE":1}` e attivate il template, modificate la password admin, verificate che siano attivi HTTP API e/o MQTT se volete utilizzare questa opzione e salvate.
+ il dispositivo si riavvierà e quando proverete ad accedere alla web GUI vi chiederà le credenziali. Di default il nome utente è admin (per cambiarlo va modificato il codice sorgente del dispositivo) e la password settata in precedenza.
+ è possibile fare un test con il terminale tramite il comando: `curl --user admin:password  http://10.42.0.84/cm?cmnd=Power%20toggle` il correntto funzionamento viene mostrato sia con il numore dell'interruttore e dal json di risposta con lo stato dell'interruttore

# Architettura del software
Avendo a disposizione un dispositivo (raspberry) perfomante possiamo implementare un sistema con tecnologie elaborate anche se i requisiti non lo richiederebbero.
**NB per ognuno dei sviluppi presentati si provvederanno documentazioni ad hoc**

versione base 1:
+ flask


versione base 2:
+ nestjs
+ react
+ mongodb

L'idea per aumentare la complessità del sistema consiste:
+ utilizzo di docker con swarm per l'orchestrazione
+ mongodb per il salvataggio di settaggi
+ influxdb per il salvataggio dei campioni di temperatura 
+ nginx per l'accesso alle API
+ react frontend
+ nestjs gestione del modello MVC
+ python per il recupero temporizzato dei campioni dai sensori



# Gestione del progetto git

Per ogni versione utilizzero un repo master (birra-master) che conterrà tutte le versioni sotto forma di subtree e per ogni versione ci sarà il suo repo specifico.

piccolo elenco di comandi per il subtree:
+ aggiungere un repo remoto al progetto: `git remote add alias-repo https://github.com/utente/repo.git`
+ aggiungere un repo come subtree : `git subtree add --prefix=percorso/cartella/repo alias-repo branch` ps se non va l'alias potete inserire direttamente l'https
+ eseguire il push del subtree repo : `git subtree push --prefix=percorso/cartella/repo alias-repo branch`