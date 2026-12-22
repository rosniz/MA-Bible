from django.urls import include, path
from rest_framework.routers import SimpleRouter

from .views import CombatViewSet, categories

app_name = 'combats'

router = SimpleRouter()
router.register(r'', CombatViewSet, basename='combat')

urlpatterns = [
    path('categories/', categories, name='categories'),
    path('', include(router.urls)),
]
