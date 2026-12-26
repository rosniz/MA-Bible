from django.urls import path

from .views import audio, devotion

app_name = 'devotions'

urlpatterns = [
    path('', devotion, name='devotion'),
    path('audio/', audio, name='audio'),
]
