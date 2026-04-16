import sqlite3
from datetime import datetime
import json
import click
from flask.cli import with_appcontext
from flask import (
    Blueprint, flash,  redirect, render_template, request, session, url_for, current_app, g,jsonify
)

def get_db():
    if 'db' not in g:
        g.db = sqlite3.connect(
            current_app.config['DATABASE'],
            detect_types=sqlite3.PARSE_DECLTYPES
        )
        g.db.row_factory = sqlite3.Row

    return g.db


def close_db(e=None):
    db = g.pop('db', None)

    if db is not None:
        db.close()

def init_db():
    db = get_db()

    with current_app.open_resource('schema.sql') as f:
        db.executescript(f.read().decode('utf8'))


@click.command('init-db')
def init_db_command():
    """Clear the existing data and create new tables."""
    init_db()
    click.echo('Initialized the database.')

def init_app(app):
    app.teardown_appcontext(close_db)
    app.cli.add_command(init_db_command)


bp = Blueprint('health', __name__)


@bp.route('/health/db')
def check_db():
    try:
        db = get_db()
        # Esegue una query semplice per verificare la connessione
        db.execute( 'SELECT * FROM user ')
        return json.dumps({"status": "ok", "message": "Database connesso"}), 200
    except Exception as e:
        return json.dumps({"status": "error", "message": str(e)}), 500
