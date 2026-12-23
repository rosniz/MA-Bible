from django.urls import path
from rest_framework.routers import SimpleRouter

from .views import MeditationViewSet, guest

app_name = 'meditation'

router = SimpleRouter()
router.register(r'', MeditationViewSet, basename='meditation')

urlpatterns = [path('guest/', guest, name='guest'), *router.urls]
