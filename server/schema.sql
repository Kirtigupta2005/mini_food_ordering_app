CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  mobile TEXT NOT NULL,
  salt TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  token TEXT
);

CREATE TABLE IF NOT EXISTS foods (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  image TEXT NOT NULL,
  price INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS orders (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  amount REAL NOT NULL,
  name TEXT NOT NULL,
  mobile TEXT NOT NULL,
  address TEXT NOT NULL,
  pincode TEXT NOT NULL,
  device_id TEXT,
  razorpay_order_id TEXT,
  payment_id TEXT,
  payment_status TEXT NOT NULL,
  order_status TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users (id)
);

CREATE TABLE IF NOT EXISTS order_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  order_id INTEGER NOT NULL,
  food_name TEXT NOT NULL,
  price INTEGER NOT NULL,
  quantity INTEGER NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders (id)
);

INSERT OR IGNORE INTO foods (id, name, description, image, price) VALUES
  (1, 'Paneer Burger', 'Crispy paneer patty with lettuce and mayo', '/images/1.jpg', 149),
  (2, 'Veg Pizza', 'Cheese, onion, capsicum and tomato', '/images/2.jpg', 249),
  (3, 'Paneer Roll', 'Spicy paneer wrapped in a soft paratha', '/images/3.jpg', 129),
  (4, 'Veg Thali', 'Dal, sabzi, rice, roti and salad', '/images/4.jpg', 199);
