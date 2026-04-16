#!/bin/bash
# per renderlo avviabile senza specificare bash prima del nome del file bisogna 
# dare i permessi di esecuzione al file con il comando chmod +x nome_file
# docker build . -t birra-v1 -f flask.Dockerfile
docker run -it -p 5000:5000 birra-v1:latest 