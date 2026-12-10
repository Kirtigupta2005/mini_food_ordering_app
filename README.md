# Mini Food Ordering App

Flutter app with a Dart backend and an SQLite database. Users can register,
browse food, add items to the cart, pay with Razorpay (test mode) and see
their orders.

## Run

1. Start the server and keep this terminal open:

       cd server
       dart pub get
       dart run server.dart

   Use `dart run server.dart`. Plain `dart server.dart` cannot load SQLite.

2. In a second terminal, from the project folder, start the app:

       flutter pub get
       flutter run

On a real phone (USB), run `adb reverse tcp:8080 tcp:8080` and then
`flutter run --dart-define=API_URL=http://localhost:8080`.

**Test login:** `demo@food.app` / `demo123`

**Test payment:** Proceed to Payment > Netbanking > any bank > Success

## Secret files

These files go in the `server` folder. Git ignores them.

| File | Used for |
| --- | --- |
| `razorpay_keys.json` | Payments (required) |
| `email_keys.json` | Confirmation email |
| `firebase_key.json` | Push notification |

`razorpay_keys.json` (Razorpay dashboard > Test Mode > API Keys):

    {"key_id": "rzp_test_...", "key_secret": "..."}

`email_keys.json` (Google account > Security > 2-Step Verification >
App passwords):

    {"email": "you@gmail.com", "app_password": "16 letter app password"}

`firebase_key.json`: Firebase console > Project settings > Service accounts >
Generate new private key. Rename the downloaded file.

The app's own Firebase file is `android/app/google-services.json`.

## API

All except the first three need the login token in the `Authorization` header.

| Method | Path | Used for |
| --- | --- | --- |
| POST | `/register` | Create account |
| POST | `/login` | Log in, returns the token |
| GET | `/foods` | Menu |
| POST | `/orders` | Save an order |
| POST | `/payment/create` | Create a Razorpay order |
| POST | `/payment/verify` | Check the payment and confirm the order |
| GET | `/orders` | My orders |
| GET | `/orders/{id}` | One order |

Postman: import `postman_collection.json`.

## Database

Tables are in `server/schema.sql`. The server creates `server/food.db` the
first time it starts.

## Folders

| Folder | What is inside |
| --- | --- |
| `lib/screens` | App screens |
| `lib/provider` | State (login, food list, cart) |
| `lib/service` | API calls and notifications |
| `lib/models` | Food and cart item classes |
| `server` | Backend |

## Food photos

From Wikimedia Commons: Aloo Tikki Burger by Vikramdewangan22889 (CC BY-SA
4.0), Vegetable pizza food by Waran R Samay (CC BY 4.0), Paneer kathi roll
homemade by Shafana jasmine (CC BY-SA 4.0), Vegetarian Thali 3 by Ganesh
Mohan T (CC BY-SA 4.0).
