"""
Main URL configuration.
"""
from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
from apps.users.web import delete_account_confirm, delete_account_page, privacy_page
from drf_spectacular.views import (
    SpectacularAPIView,
    SpectacularRedocView,
    SpectacularSwaggerView,
)

urlpatterns = [
    # Admin
    path('admin/', admin.site.urls),

    # Page web de suppression du compte (exigée par Google Play)
    path('compte/supprimer/', delete_account_page, name='delete-account-page'),
    path('compte/supprimer/confirmer/<str:token>/', delete_account_confirm, name='delete-account-confirm'),

    # Politique de confidentialité (fiche Google Play)
    path('confidentialite/', privacy_page, name='privacy'),
    path('privacy/', privacy_page),
    
    # API Documentation
    path('api/schema/', SpectacularAPIView.as_view(), name='schema'),
    path('api/docs/', SpectacularSwaggerView.as_view(url_name='schema'), name='swagger-ui'),
    path('api/redoc/', SpectacularRedocView.as_view(url_name='schema'), name='redoc'),
    
    # API v1
    path('api/v1/auth/token/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('api/v1/auth/token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('api/v1/users/', include('apps.users.urls')),
    path('api/v1/bible/', include('apps.bible.urls')),
    path('api/v1/ai/', include('apps.ai_engine.urls')),
    path('api/v1/combats/', include('apps.combats.urls')),
    path('api/v1/meditations/', include('apps.meditation.urls')),
    path('api/v1/devotions/', include('apps.devotions.urls')),
]

# Serve media files in development
if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)