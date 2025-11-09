# ...existing code...
import pytest
from app import app, tasks

@pytest.fixture
def client():
    app.config['TESTING'] = True
    with app.test_client() as client:
        yield client

def setup_function():
    # ensure isolated state for each test
    tasks.clear()

def test_get_tasks_empty(client):
    rv = client.get('/tasks')
    assert rv.status_code == 200
    assert b"Tasks" in rv.data

def test_get_add_form(client):
    rv = client.get('/tasks/add')
    assert rv.status_code == 200
    assert b"Add Task" in rv.data

def test_post_add_task_success(client):
    rv = client.post('/tasks/add', data={'title': 'Buy milk', 'description': '2 liters'}, follow_redirects=True)
    assert rv.status_code == 200
    assert b"Buy milk" in rv.data
    assert len(tasks) == 1

def test_post_add_task_missing_title(client):
    rv = client.post('/tasks/add', data={'title': '', 'description': 'no title'})
    assert rv.status_code == 200
    assert b"Title is required" in rv.data or b"Title is required." in rv.data