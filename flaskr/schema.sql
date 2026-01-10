DROP TABLE IF EXISTS user;
DROP TABLE IF EXISTS post;

CREATE TABLE user (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL
);


CREATE TABLE post (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  author_id INTEGER NOT NULL,
  created TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  FOREIGN KEY (author_id) REFERENCES user (id)
);

CREATE TABLE config_data (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  created TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_user TIMESTAMP,/*timestamp preso dal dispositivo del richiedente*/
  recipe TEXT NOT NULL,
  configure TEXT NOT NULL, /*configure è un json con struttura {algorithm:"", step:[{theshold:FLOAT,activate_status:UP|DOWN, period:timestamp}]}*/
  samples TEXT, /*samples è un json [{t1:float, t2:float, timestamp}]*/
  active BOOLEAN 
);


CREATE TABLE interruttore (
   id INTEGER PRIMARY KEY,
   stato BOOLEAN
)