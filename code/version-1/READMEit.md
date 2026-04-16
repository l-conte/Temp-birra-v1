# Temp-birra-v1
Prima versione per il controllo della temperatura nella fase di fermentaizone della birra

# Uso

Per lanciare l'applicazione possiamo utilizzare i comandi presenti nel file start.sh

# Architettura
Partendo alla funzinalità seguenti:
+ connessione e salvataggio dei dati di temperatura provenienti dal sensore
+ attivazione / deattivazione del interruttore smart
+ settaggio della temperatura di interesse da tenere per tutto il periodo della fermentazione
+ programmazione della temperatura nel periodo di fermentazione ed eventualmente rifermentazione in bottiglia
+ visualizzazione dell'andamento della temperatura nel tempo della fermentazione e grafico della delle temperature programmate
+ cambio algoritmo del controllo della temperatura

A partire dalle caratteristiche sopra elencate bisogna sviluppare un sistema che:
+ raccolga i dati dai sensori ogni x secondi
+ cambi lo stato dell'interruttore una volta che attraversa la sogli definita nella configurazione
+ permetta di configurare i parametri utili al corretto funzionamento: temperatura soglia, periodo della sogli, tempo di attività
+ visualizzi l'anamento nel tempo della temperatura 

Per sviluppare queste caratteristiche utilizzero Python con Flask per una versione minimale e funzionante.
Le tecnologie che utilizzeremo sono:
+ Flask come gestore API e server
+ SQLlite per la gestione dei dati 
+ un processo in background che si occuperà di leggere i dati dai sensori e cambiare lo stato dell'interruttore



