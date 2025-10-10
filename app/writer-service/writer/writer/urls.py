
from django.urls import path
from . import views

urlpatterns = [
    path('books/create/', views.createBook, name='create-book'),
    path('books/<int:pk>/update/', views.updateBook, name='update-book'),
]
