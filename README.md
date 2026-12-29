

# Flutter shop and Django API

The [Flutter client](shop_app/lib/main.dart) uses a [Django REST backend](backend/shop_app/urls.py) with catalog, cart, order, review and wallet routes. This is a development project. Checkout and payment behavior have not been verified here.

## Inspect locally

From the repository root run `python3 checks.py` with Python 3.10+. The same offline CI check inspects router registrations for missing or duplicate prefixes. It does not import the application or open a database.

For a disposable development copy, review settings and supply a fresh empty database and local media directory first. Do not reuse the tracked database, credentials or uploaded files. In a Python virtual environment run the following from the root.

```sh
python -m pip install -r backend/requirements.txt
cd backend
python manage.py check
python manage.py migrate
python manage.py runserver 127.0.0.1:8000
```

Open [Swagger](http://127.0.0.1:8000/swagger/) to inspect the API. In a second terminal enter `shop_app/` from the root, use Flutter with Dart 3.7.2 or compatible 3.x, then run `flutter pub get`, `flutter analyze` and `flutter run`. Check the client API address for your target device if requests fail. Stop the development server with Ctrl+C. Keep generated files and local data out of commits.
