from django.urls import path
from . import views

urlpatterns = [
    path('books/', views.getBooks, name='get-books'),
    path('books/<int:pk>/', views.getEvent, name='get-book'),
    path('books/<int:pk>/delete/', views.deleteBook, name='delete-book'),
]