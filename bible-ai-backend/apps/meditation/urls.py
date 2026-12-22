from rest_framework.routers import SimpleRouter

from .views import MeditationViewSet

app_name = 'meditation'

router = SimpleRouter()
router.register(r'', MeditationViewSet, basename='meditation')

urlpatterns = router.urls
