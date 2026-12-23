"""
Page web de suppression du compte, exigée par Google Play pour les apps
qui permettent de créer un compte : elle doit marcher sans l'application.
"""
from django import forms
from django.contrib.auth import authenticate
from django.core.cache import cache
from django.shortcuts import render
from django.views.decorators.http import require_http_methods

_MAX_TRIES = 10  # par adresse IP et par heure


class DeleteAccountForm(forms.Form):
    email = forms.EmailField(label='Adresse e-mail')
    password = forms.CharField(label='Mot de passe', widget=forms.PasswordInput)
    confirm = forms.BooleanField(label='Je comprends que mes combats, méditations et notes seront effacés '
                                       'définitivement.')


@require_http_methods(['GET', 'POST'])
def delete_account_page(request):
    form = DeleteAccountForm(request.POST or None)
    error = None
    if request.method == 'POST' and form.is_valid():
        ip = request.META.get('HTTP_X_REAL_IP') or request.META.get('REMOTE_ADDR', '')
        key = f'delete-account:{ip}'
        tries = cache.get(key, 0)
        if tries >= _MAX_TRIES:
            error = 'Trop de tentatives. Réessaie dans une heure.'
        else:
            cache.set(key, tries + 1, 3600)
            user = authenticate(request, email=form.cleaned_data['email'], password=form.cleaned_data['password'])
            if user is None:
                error = 'Adresse e-mail ou mot de passe incorrect.'
            else:
                user.delete()
                return render(request, 'users/delete_account.html', {'deleted': True})
    return render(request, 'users/delete_account.html', {'form': form, 'error': error})
