"""
Pages web publiques exigées par Google Play : suppression du compte (elle doit
marcher sans l'application) et politique de confidentialité.
"""
import logging

from django import forms
from django.conf import settings
from django.contrib.auth import authenticate
from django.core import signing
from django.core.cache import cache
from django.core.mail import send_mail
from django.shortcuts import render
from django.urls import reverse
from django.views.decorators.http import require_GET, require_http_methods

from .models import User

logger = logging.getLogger(__name__)

_MAX_TRIES = 10  # par adresse IP et par heure
_LINK_SALT = 'jericho.delete-account'
_LINK_MAX_AGE = 3600  # le lien envoyé par e-mail vaut une heure


class DeleteAccountForm(forms.Form):
    email = forms.EmailField(label='Adresse e-mail')
    password = forms.CharField(label='Mot de passe', widget=forms.PasswordInput, required=False)
    confirm = forms.BooleanField(label='Je comprends que mes combats, méditations et notes seront effacés '
                                       'définitivement.')


def _too_many_tries(request):
    ip = request.META.get('HTTP_X_REAL_IP') or request.META.get('REMOTE_ADDR', '')
    key = f'delete-account:{ip}'
    tries = cache.get(key, 0)
    if tries >= _MAX_TRIES:
        return True
    cache.set(key, tries + 1, 3600)
    return False


def _link_token(user):
    # Le lien ne vaut plus rien si le mot de passe change ou si le compte est recréé.
    return signing.dumps({'u': user.pk, 'p': user.password[-16:]}, salt=_LINK_SALT)


def _user_from_token(token):
    try:
        data = signing.loads(token, salt=_LINK_SALT, max_age=_LINK_MAX_AGE)
    except signing.BadSignature:
        return None
    user = User.objects.filter(pk=data.get('u'), is_active=True).first()
    if user is None or user.password[-16:] != data.get('p'):
        return None
    return user


def _send_link(request, user):
    url = request.build_absolute_uri(reverse('delete-account-confirm', args=[_link_token(user)]))
    body = (f"Bonjour {user.first_name or ''},\n\n"
            "Tu as demandé à supprimer ton compte Jéricho. Pour confirmer, ouvre ce lien (valable une heure) :\n\n"
            f"{url}\n\n"
            "Si tu n'es pas à l'origine de cette demande, ignore simplement cet e-mail : rien ne sera supprimé.\n\n"
            "Que Dieu te garde,\nJéricho")
    send_mail('Confirme la suppression de ton compte Jéricho', body, settings.DEFAULT_FROM_EMAIL, [user.email])


@require_http_methods(['GET', 'POST'])
def delete_account_page(request):
    form = DeleteAccountForm(request.POST or None)
    error = None
    if request.method == 'POST' and form.is_valid():
        if _too_many_tries(request):
            error = 'Trop de tentatives. Réessaie dans une heure.'
        elif form.cleaned_data['password']:
            user = authenticate(request, email=form.cleaned_data['email'], password=form.cleaned_data['password'])
            if user is None:
                error = 'Adresse e-mail ou mot de passe incorrect.'
            else:
                user.delete()
                return render(request, 'users/delete_account.html', {'deleted': True})
        else:
            # Sans mot de passe (compte Google) : un lien de confirmation part vers l'adresse.
            # La réponse est la même que le compte existe ou non.
            email = form.cleaned_data['email'].strip()
            user = User.objects.filter(email__iexact=email, is_active=True).first()
            if user is not None:
                try:
                    _send_link(request, user)
                except Exception:
                    logger.exception('Envoi du lien de suppression impossible')
                    error = "L'e-mail n'a pas pu être envoyé. Réessaie plus tard."
            if error is None:
                return render(request, 'users/delete_account.html', {'link_sent': True})
    return render(request, 'users/delete_account.html', {'form': form, 'error': error})


@require_http_methods(['GET', 'POST'])
def delete_account_confirm(request, token):
    user = _user_from_token(token)
    if user is None:
        return render(request, 'users/delete_account.html', {'bad_link': True}, status=400)
    if request.method == 'POST':
        user.delete()
        return render(request, 'users/delete_account.html', {'deleted': True})
    return render(request, 'users/delete_account.html', {'confirm_email': user.email})


@require_GET
def privacy_page(request):
    return render(request, 'users/privacy.html', {'contact': 'contact@visiontechsarl.com'})
