import os

import psycopg2
from flask import Flask, jsonify, request

app = Flask(__name__)


def connect():
    conn = psycopg2.connect(
        host=os.environ["DB_HOST"],
        dbname=os.environ["DB_NAME"],
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
        connect_timeout=3,
    )
    with conn, conn.cursor() as cur:
        cur.execute(
            "CREATE TABLE IF NOT EXISTS orders (id serial PRIMARY KEY, item text NOT NULL)"
        )
    return conn


@app.route("/")
def index():
    return "shop OK\n"


@app.route("/orders", methods=["GET", "POST"])
def orders():
    conn = connect()
    try:
        with conn, conn.cursor() as cur:
            if request.method == "POST":
                cur.execute("INSERT INTO orders (item) VALUES (%s)", (request.form["item"],))
            cur.execute("SELECT id, item FROM orders ORDER BY id")
            return jsonify([{"id": i, "item": item} for i, item in cur.fetchall()])
    finally:
        conn.close()


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000)
