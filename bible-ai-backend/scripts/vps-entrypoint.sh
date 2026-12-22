#!/bin/bash
set -e

echo "🚀 Starting MA-Bible API (VPS)..."

python manage.py migrate --noinput
python manage.py collectstatic --noinput

# Idempotent : ne fait rien si la Bible est déjà chargée.
python manage.py load_bible_data

# Superuser créé seulement si les variables sont définies (pas de mot de passe en dur).
if [ -n "$DJANGO_SUPERUSER_EMAIL" ] && [ -n "$DJANGO_SUPERUSER_PASSWORD" ]; then
  python manage.py shell -c "
import os
from django.contrib.auth import get_user_model
User = get_user_model()
email = os.environ['DJANGO_SUPERUSER_EMAIL']
if not User.objects.filter(email=email).exists():
    User.objects.create_superuser(email=email, password=os.environ['DJANGO_SUPERUSER_PASSWORD'], first_name='Admin')
    print('✅ Superuser created: ' + email)
else:
    print('ℹ️  Superuser already exists')
"
fi

exec gunicorn config.wsgi:application \
  --bind 0.0.0.0:8000 \
  --workers "${GUNICORN_WORKERS:-2}" \
  --timeout 120 \
  --access-logfile -
