# The app's controllers

from django.shortcuts import render
from django.http import JsonResponse
from rest_framework.response import Response
from rest_framework.decorators import api_view

from shared.models import Library
from shared.serializers import LibrarySerializer

# Health check endpoint
def health_check(request):
    return JsonResponse({'status': 'healthy', 'service': 'writer'})

#create a book
@api_view(['POST'])
def createBook(request):
    serializer = LibrarySerializer(data=request.data)

    if serializer.is_valid():
        serializer.save()
        return Response(serializer.data, status=201)

    print("Errors:", serializer.errors)
    return Response(serializer.errors, status=400)

#update a book
@api_view(['PUT'])
def updateBook(request, pk):
    try:
        book = Library.objects.get(id=pk)
    except Library.DoesNotExist:
        return Response(status=404)

    serializer = LibrarySerializer(instance=book, data=request.data)
    if serializer.is_valid():
        serializer.save()
        return Response(serializer.data)
    return Response(serializer.errors, status=400)