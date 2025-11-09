# ...existing code...
from flask import Flask, render_template, request, redirect, url_for

app = Flask(__name__)

# Copilot will suggest routes and logic as you type
# ...existing code...

# In-memory task store
tasks = []

@app.route('/tasks')
def list_tasks():
    # Simple HTML list of tasks (fallback if no template)
    items = ''.join(f"<li><strong>{t['title']}</strong>: {t.get('description','')}</li>" for t in tasks)
    return f"<h1>Tasks</h1><ul>{items}</ul><a href='/tasks/add'>Add task</a>"

def _get_form_data():
    """Extract and normalize form fields from the request."""
    title = request.form.get('title', '').strip()
    description = request.form.get('description', '').strip()
    return title, description

def _validate_task(title):
    """Return an error message if validation fails, otherwise None."""
    if not title:
        return "Title is required."
    return None

def _render_add_form(error=None, title='', description=''):
    """Try rendering a template; fall back to a simple HTML form."""
    try:
        return render_template('add_task.html', error=error, title=title, description=description)
    except Exception:
        error_html = f"<p style='color:red'>{error}</p>" if error else ""
        return f"""
        <h1>Add Task</h1>
        {error_html}
        <form method="post" action="{url_for('add_task')}">
          <label>Title: <input name="title" value="{title}"></label><br>
          <label>Description: <textarea name="description">{description}</textarea></label><br>
          <button type="submit">Add</button>
        </form>
        <a href="{url_for('list_tasks')}">Back</a>
        """

@app.route('/tasks/add', methods=['GET', 'POST'])
def add_task():
    if request.method == 'POST':
        title, description = _get_form_data()
        error = _validate_task(title)
        if error:
            return _render_add_form(error=error, title=title, description=description)
        tasks.append({'title': title, 'description': description})
        return redirect(url_for('list_tasks'))

    # GET
    return _render_add_form()
# filepath: c:\Users\vk345\task-manager\app.py
# ...existing code...
from flask import Flask, render_template, request, redirect, url_for

app = Flask(__name__)

# Copilot will suggest routes and logic as you type
# ...existing code...

# In-memory task store
tasks = []

@app.route('/tasks')
def list_tasks():
    # Simple HTML list of tasks (fallback if no template)
    items = ''.join(f"<li><strong>{t['title']}</strong>: {t.get('description','')}</li>" for t in tasks)
    return f"<h1>Tasks</h1><ul>{items}</ul><a href='/tasks/add'>Add task</a>"

def _get_form_data():
    """Extract and normalize form fields from the request."""
    title = request.form.get('title', '').strip()
    description = request.form.get('description', '').strip()
    return title, description

def _validate_task(title):
    """Return an error message if validation fails, otherwise None."""
    if not title:
        return "Title is required."
    return None

def _render_add_form(error=None, title='', description=''):
    """Try rendering a template; fall back to a simple HTML form."""
    try:
        return render_template('add_task.html', error=error, title=title, description=description)
    except Exception:
        error_html = f"<p style='color:red'>{error}</p>" if error else ""
        return f"""
        <h1>Add Task</h1>
        {error_html}
        <form method="post" action="{url_for('add_task')}">
          <label>Title: <input name="title" value="{title}"></label><br>
          <label>Description: <textarea name="description">{description}</textarea></label><br>
          <button type="submit">Add</button>
        </form>
        <a href="{url_for('list_tasks')}">Back</a>
        """

@app.route('/tasks/add', methods=['GET', 'POST'])
def add_task():
    if request.method == 'POST':
        title, description = _get_form_data()
        error = _validate_task(title)
        if error:
            return _render_add_form(error=error, title=title, description=description)
        tasks.append({'title': title, 'description': description})
        return redirect(url_for('list_tasks'))

    # GET
    return _render_add_form()

# ...existing code...
# ...existing code...
if __name__ == "__main__":
    app.run(debug=True, host="127.0.0.1", port=8001)