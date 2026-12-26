/// Identifiant client OAuth « Application Web » de Google Cloud, pour « Continuer avec Google ».
/// Il n'est pas secret : le serveur n'accepte que les jetons émis pour lui.
/// Projet Google Cloud « Jericho » (client « Jéricho serveur »).
const googleWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue: '1075693613770-spaik2ppt1lj2vg0mr2i7ialq0gj55uj.apps.googleusercontent.com',
);

/// Soutenir Jéricho : comptes Mobile Money qui reçoivent les dons (Cameroun).
const donationName = 'Rosni Fombeu';
const orangeMoneyNumber = '695538075';
const mtnMoMoNumber = '674554947';
