from flask import (
    Blueprint, flash, g, redirect, render_template, request, url_for
)
from werkzeug.exceptions import abort

from flaskr.auth import login_required
from flaskr.db import get_db

bp = Blueprint('temperature', __name__)


@bp.route('/')
def index():
    db = get_db()
    fermentazioni = db.execute(
        'SELECT p.id, created, created_user, recipe, configure, samples, active'
        ' FROM config_data p'
        ' ORDER BY created DESC'
    ).fetchall()
    return render_template('temperature/index.html', fermentazioni=fermentazioni)