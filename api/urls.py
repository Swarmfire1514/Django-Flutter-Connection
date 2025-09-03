from django.urls import path
from . import views

urlpatterns = [
    path('',views.getData),
    path('addData/',views.addItem),
    path('delData/',views.delItem),
    path('editData/<int:item_id>',views.editItem),
]