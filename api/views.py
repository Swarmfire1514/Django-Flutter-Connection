from rest_framework.response import Response
from rest_framework.decorators import api_view
from rest_framework import status
from base.models import Item
from .serializers import ItemSerializer

# Create your views here.
@api_view(['GET'])
def getData(request):
    items = Item.objects.all()
    serializer = ItemSerializer(items, many=True) 
    return Response(serializer.data)

@api_view(['POST'])
def addItem(request):
    serializer = ItemSerializer(data=request.data)
    if serializer.is_valid():
        serializer.save()
    return Response(serializer.data)

@api_view(['POST'])
def delItem(request):
    item_id = request.data.get('id')
    if not item_id:
        return Response({"error":"ID is required"}, status = status.HTTP_400_BAD_REQUEST)
    
    try:
        item = Item.objects.get(id=item_id)
        item.delete()
        return Response({"success": f"Item {item_id} deleted"}, status=status.HTTP_200_OK)
    except Item.DoesNotExist:
        return Response({"error": "Item not found"}, status=status.HTTP_404_NOT_FOUND)
    
@api_view(['POST'])
def editItem(request,item_id):
    try:
        item = Item.objects.get(id=item_id)
    except:
        return Response({"error":"Item not found"},status=status.HTTP_404_NOT_FOUND)
    
    serializer = ItemSerializer(item, data=request.data, partial=True)
    if serializer.is_valid():
        serializer.save()
        return Response(serializer.data, status.HTTP_200_OK)
    else:
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)