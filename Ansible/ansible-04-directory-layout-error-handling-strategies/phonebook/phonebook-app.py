import os
from flask import Flask, render_template, request
from flaskext.mysql import MySQL

app = Flask(__name__)
app.config.update(
    MYSQL_DATABASE_HOST=os.getenv('PHONEBOOK_DB_HOST', '127.0.0.1'),
    MYSQL_DATABASE_USER=os.getenv('PHONEBOOK_DB_USER', 'phonebook_app'),
    MYSQL_DATABASE_PASSWORD=os.getenv('PHONEBOOK_DB_PASSWORD', ''),
    MYSQL_DATABASE_DB=os.getenv('PHONEBOOK_DB_NAME', 'phonebook_db'),
    MYSQL_DATABASE_PORT=int(os.getenv('PHONEBOOK_DB_PORT', '3306')),
)
mysql = MySQL()
mysql.init_app(app)

def execute(sql, params=(), mode='all'):
    connection = mysql.connect()
    cursor = connection.cursor()
    try:
        cursor.execute(sql, params)
        if mode == 'one': return cursor.fetchone()
        if mode == 'all': return cursor.fetchall()
        connection.commit()
        return None
    finally:
        cursor.close()
        connection.close()

def init_phonebook_db():
    execute('''CREATE TABLE IF NOT EXISTS phonebook (id INT NOT NULL AUTO_INCREMENT, name VARCHAR(100) NOT NULL, number VARCHAR(100) NOT NULL, PRIMARY KEY (id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4''', mode='none')

def find_persons(keyword):
    rows = execute('SELECT id, name, number FROM phonebook WHERE name LIKE %s ORDER BY name', ('%' + keyword.strip() + '%',))
    return [{'id': r[0], 'name': r[1].title(), 'number': r[2]} for r in rows]

def insert_person(name, number):
    row = execute('SELECT id FROM phonebook WHERE LOWER(name)=LOWER(%s)', (name.strip(),), 'one')
    if row: return 'That contact already exists.'
    execute('INSERT INTO phonebook (name, number) VALUES (%s, %s)', (name.strip(), number.strip()), 'none')
    return 'Contact added successfully.'

def update_person(name, number):
    row = execute('SELECT id FROM phonebook WHERE LOWER(name)=LOWER(%s)', (name.strip(),), 'one')
    if not row: return 'Contact not found.'
    execute('UPDATE phonebook SET number=%s WHERE id=%s', (number.strip(), row[0]), 'none')
    return 'Contact updated successfully.'

def delete_person(name):
    row = execute('SELECT id FROM phonebook WHERE LOWER(name)=LOWER(%s)', (name.strip(),), 'one')
    if not row: return 'Contact not found.'
    execute('DELETE FROM phonebook WHERE id=%s', (row[0],), 'none')
    return 'Contact deleted successfully.'

def validate(name, number=None):
    if not name or not name.strip() or name.strip().isdecimal(): return 'Enter a valid name.'
    if number is not None and (not number.strip() or not number.strip().isdecimal()): return 'Phone number must contain digits only.'
    return None

@app.route('/', methods=['GET', 'POST'])
def index():
    keyword = request.form.get('username', '').strip()
    people = find_persons(keyword) if request.method == 'POST' and keyword else []
    return render_template('index.html', persons_html=people, keyword=keyword, show_result=request.method == 'POST', developer_name='Phonebook Lab')

@app.route('/add', methods=['GET', 'POST'])
def add():
    msg = result = None
    if request.method == 'POST':
        name, number = request.form.get('username', ''), request.form.get('phonenumber', '')
        msg = validate(name, number)
        if not msg: result = insert_person(name, number)
    return render_template('add-update.html', action_name='save', not_valid=bool(msg), message=msg, show_result=result is not None, result_html=result, developer_name='Phonebook Lab')

@app.route('/update', methods=['GET', 'POST'])
def update():
    msg = result = None
    if request.method == 'POST':
        name, number = request.form.get('username', ''), request.form.get('phonenumber', '')
        msg = validate(name, number)
        if not msg: result = update_person(name, number)
    return render_template('add-update.html', action_name='update', not_valid=bool(msg), message=msg, show_result=result is not None, result_html=result, developer_name='Phonebook Lab')

@app.route('/delete', methods=['GET', 'POST'])
def delete():
    msg = result = None
    if request.method == 'POST':
        name = request.form.get('username', '')
        msg = validate(name)
        if not msg: result = delete_person(name)
    return render_template('delete.html', not_valid=bool(msg), message=msg, show_result=result is not None, result_html=result, developer_name='Phonebook Lab')

if __name__ == '__main__':
    init_phonebook_db()
    app.run(host='0.0.0.0', port=int(os.getenv('PORT', '8080')))
