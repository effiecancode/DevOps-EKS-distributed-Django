from django.urls import path
from . import views

urlpatterns = [
    path('', views.health_check, name='health-check'),
    path('health/', views.health_check, name='health'),
    path('books/', views.getBooks, name='get-books'),
    path('books/<int:pk>/', views.getBook, name='get-book'),
    path('books/<int:pk>/delete/', views.deleteBook, name='delete-book'),
]