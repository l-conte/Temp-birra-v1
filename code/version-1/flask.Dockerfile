FROM python:slim

#ENV FLASK_APP=flaskr/__init__.py
# aggiungere il volume con il progetto cosi da poter aggiornare il file con i dati di db
COPY ./flaskr /home/flaskr
COPY ./requirements.txt /home

WORKDIR /home

EXPOSE 5000 
# installo dipendenze
RUN pip install -r requirements.txt

# inizializzo i db
RUN ["flask", "--app", "flaskr", "init-db"]



# attenzione agli spazi potrebbe non leggere i comandi se presenti
# la definizione dei comandi come un vettore viene definaita json form o (exec form) ha delle differenze 
# rispetto alla definizione tramite il comando run (shell form) come ad esempio la concatenazione di più 
# comandi con la forma del &&
#CMD [ "waitress-serve", "--call", 'flaskr:create_app'" ]
CMD ["flask","--app", "flaskr", "run", "-h", "0.0.0.0", "--debug" ]
#ENTRYPOINT ["flask"]
# CMD supporta entrambe le forme mentre ENTRYPOINT supporta solo la forma exec
#CMD [ "sh" ]
