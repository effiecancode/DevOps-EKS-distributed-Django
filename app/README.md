## Services microservice architecture from

├── shared/
│   ├── __init__.py
│   ├── models.py              # Shared database models
│   ├── serializers.py         # Shared DRF serializers
│   └── permissions.py
├── apps/
│   ├── reader-service/
│   │   ├── config/
│   │   │   ├── __init__.py
│   │   │   ├── settings.py
│   │   │   ├── urls.py
│   │   │   └── wsgi.py
│   │   ├── api/
│   │   │   ├── __init__.py
│   │   │   ├── views.py       # Read & Delete views only
│   │   │   ├── urls.py
│   │   │   └── middleware.py
│   │   ├── manage.py
│   │   ├── requirements.txt
│   │   ├── Dockerfile
│   │   └── .env.example
│   └── writer-service/
│       ├── config/
│       │   ├── __init__.py
│       │   ├── settings.py
│       │   ├── urls.py
│       │   └── wsgi.py
│       ├── api/
│       │   ├── __init__.py
│       │   ├── views.py       # Create & Update views only
│       │   ├── urls.py
│       │   └── middleware.py
│       ├── manage.py
│       ├── requirements.txt
│       ├── Dockerfile
│       └── .env.example
└── docker-compose.yml