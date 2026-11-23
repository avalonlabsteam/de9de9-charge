/// Every text the agent reads, in French (the language of the field team and
/// of the server's messages). Kept in one place so a translation is one file.
abstract final class AppStrings {
  static const appName = 'De9de9 Scanner';

  // ── Common ────────────────────────────────────────────────────────────
  static const retry = 'Réessayer';
  static const cancel = 'Annuler';
  static const refresh = 'Actualiser';

  // ── Errors (used when the server gave no message) ─────────────────────
  static const errorGeneric = 'Une erreur est survenue. Réessayez.';
  static const errorOffline =
      'Pas de connexion internet. Vérifiez votre connexion et réessayez.';
  static const errorTimeout =
      'Le serveur met trop de temps à répondre. Réessayez.';
  static const errorServer =
      'Le serveur est momentanément indisponible. Réessayez.';
  static const errorSessionExpired =
      'Votre session a expiré. Reconnectez-vous.';
  static const errorInvalidCredentials =
      'Identifiant ou mot de passe incorrect.';
  static const errorLockedOut =
      'Trop de tentatives. Compte bloqué pendant 5 minutes.';
  static const errorAccountSuspended =
      'Votre compte commercial est suspendu. Contactez votre responsable.';
  static const errorQrInvalid =
      'QR non reconnu. Scannez le QR code De9de9 du professionnel.';
  static const errorProNotFound =
      'Professionnel introuvable. Scannez de nouveau.';
  static const errorProUnavailable =
      "Ce professionnel n'est pas disponible (compte supprimé ou bloqué).";
  static const errorProEntreprise =
      'Compte entreprise : il est facturé par De9de9 Entreprise.';
  static const errorVisitNotFound = 'Visite introuvable. Scannez de nouveau.';
  static const errorVisitExpired = 'Visite expirée. Scannez de nouveau.';
  static const errorInvalidSale = 'Vente invalide.';
  static const errorCoinsOutOfRange =
      "Ce nombre de pièces n'est plus autorisé. Actualisez la visite.";
  static const errorCoinsNotInStep =
      'Le nombre de pièces ne respecte plus le pas. Actualisez la visite.';
  static const errorPlanUnavailable =
      "Cet abonnement n'est plus disponible pour ce professionnel.";
  static const errorLimitPerSale =
      'Montant supérieur à votre limite par vente.';
  static const errorLimitDaily = "Limite journalière d'encaissement atteinte.";
  static const errorIdempotencyConflict =
      'Conflit de vente. Appuyez de nouveau sur « Confirmer ».';

  // ── Login ─────────────────────────────────────────────────────────────
  static const loginTitle = 'Espace commercial';
  static const loginSubtitle =
      'Connectez-vous avec le compte fourni par De9de9.';
  static const loginField = 'E-mail ou téléphone';
  static const passwordField = 'Mot de passe';
  static const loginButton = 'Se connecter';
  static const loginHelp =
      'Mot de passe oublié ? Demandez à votre administrateur de le réinitialiser.';
  static const fieldRequired = 'Champ obligatoire';

  // ── Home ──────────────────────────────────────────────────────────────
  static String hello(String firstName) => 'Bonjour, $firstName';
  static const toHandOver = 'À remettre';
  static const toHandOverHint =
      'Encaissé, moins votre commission et ce que vous avez déjà remis';
  static const commission = 'Commission';
  static const thisMonth = 'Ce mois-ci';
  static const today = "Aujourd'hui";
  static const visits = 'Visites';
  static const sales = 'Ventes';
  static const collected = 'Encaissé';
  static const remainingToday = "Reste autorisé aujourd'hui";
  static const noDailyLimit = 'Pas de limite journalière';
  static const scanButton = 'Scanner un QR code';
  static const history = 'Historique';
  static const logout = 'Se déconnecter';
  static const logoutConfirm = 'Se déconnecter de De9de9 Scanner ?';
  static const pendingSaleTitle = 'Vente non confirmée';
  static String pendingSaleBody(String pro, String amount) =>
      "La vente à $pro ($amount) n'a pas reçu de reçu. Reprenez-la pour la "
      'confirmer : elle ne sera jamais comptée deux fois.';
  static const resume = 'Reprendre';

  // ── Scan ──────────────────────────────────────────────────────────────
  static const scanTitle = 'Scanner le QR du professionnel';
  static const scanHint =
      "Visez le « Mon QR code » affiché dans l'app De9de9 du professionnel.";
  static const scanLoading = 'Recherche du professionnel…';
  static const scanAgain = 'Scanner de nouveau';
  static const cameraDenied =
      'Accès à la caméra refusé. Autorisez-le dans les réglages du téléphone.';
  static const cameraUnavailable = 'Caméra indisponible sur cet appareil.';

  // ── Visit ─────────────────────────────────────────────────────────────
  static const checkIdentity =
      "Vérifiez que c'est bien la bonne personne avant d'encaisser.";
  static const currentPlan = 'Abonnement actuel';
  static const noPlan = 'Aucun abonnement';
  static const planInactive = 'inactif';
  static String expiresOn(String date) => 'Expire le $date';
  static const coinPacks = 'Pièces';
  static const plans = 'Abonnements';
  static String coins(int n) => '$n pièces';
  static String months(int n) => '$n mois';
  static String visitValidFor(String remaining) =>
      'Visite valide encore $remaining';
  static const visitExpiredShort = 'Expirée';
  static const visitExpiredBanner =
      'Visite expirée : scannez de nouveau pour vendre.';
  static const noOffers = 'Aucune offre disponible pour ce professionnel.';
  static const scanAnother = 'Scanner un autre professionnel';
  static const planDateOnReceipt = 'Nouvelle date indiquée sur le reçu';
  static const pendingSaleFirst =
      "Une vente est en attente de confirmation. Terminez-la d'abord.";

  // ── Confirm ───────────────────────────────────────────────────────────
  static const confirmTitle = 'Confirmer la vente';
  static String collectCash(String amount) => 'Encaisser $amount en espèces';
  static const confirmButton = 'Confirmer et encaisser';
  static const noUndo =
      "Aucune annulation possible : une erreur ne peut être corrigée que par "
      'un administrateur.';
  static const newExpiry = 'Nouvelle expiration';
  static const retrySameSale = 'Réessayer la même vente';
  static const transientHint =
      "La vente n'a peut-être pas été enregistrée. Réessayez : elle ne sera "
      'jamais comptée deux fois.';
  static const leavePendingBody =
      "Si vous quittez, la vente restera en attente sur l'accueil. Ne refaites "
      "pas de vente à ce client avant de l'avoir confirmée.";
  static const stay = 'Rester';
  static const leave = 'Quitter';

  // ── Success ───────────────────────────────────────────────────────────
  static const saleRecorded = 'Vente enregistrée';
  static const receiptReplayed =
      'Cette vente était déjà enregistrée : aucun double encaissement.';
  static const planUntil = "Abonnement jusqu'au";
  static const soldBy = 'Vendu par';
  static const paidCash = 'Payé en espèces';
  static const anotherSaleSamePro = 'Autre vente pour ce professionnel';
  static const backHome = "Retour à l'accueil";

  // ── History ───────────────────────────────────────────────────────────
  static const historyTitle = 'Mes ventes';
  static const historyEmpty = 'Aucune vente sur cette période.';
  static const allDates = 'Toutes les dates';
  static String salesCount(int n) => n <= 1 ? '$n vente' : '$n ventes';

  // ── Coins & commission ───────────────────────────────────────────────
  static String coinsRange(String min, String max) => 'De $min à $max pièces';
  static String coinPrice(String price) => '$price la pièce';
  static const limitReached = 'Limite atteinte';
  static const limitReachedHint =
      'Votre limite ne permet plus de vendre des pièces pour le moment.';
  static String yourCommission(String amount) => 'Votre commission : $amount';
  static String commissionLine(String commission, String handOver) =>
      'Votre commission : $commission · À remettre : $handOver';
  static const coinsCount = 'Nombre de pièces';
  static const enterCoins = 'Saisir le nombre de pièces';
  static String coinsStepHint(String step, String min, String max) =>
      'Par $step, de $min à $max';
  static const ok = 'OK';
  static const reloadVisit = 'Actualiser la visite';
  static String collectNowWithCommission(String amount, String commission) =>
      'Encaissez $amount · votre commission $commission';
  static String commissionWithRate(String rate) => 'Commission ($rate)';

  // ── Profile ──────────────────────────────────────────────────────────
  static const profileTitle = 'Mon profil';
  static const changePhoto = 'Changer la photo';
  static const gallery = 'Galerie';
  static const camera = 'Appareil photo';
  static const photoUpdated = 'Photo mise à jour.';
  static const agentCode = 'Code';
  static const phone = 'Téléphone';
  static const email = 'E-mail';
  static const commissionRate = 'Taux de commission';
  static const identityAdminOnly =
      'Seul un administrateur peut modifier ces informations.';

  // ── Monthly statement ────────────────────────────────────────────────
  static const statementTitle = 'Relevé du mois';
  static const settled = 'Remis';
  static const settlements = 'Remises';
  static const noSettlements = 'Aucune remise ce mois-ci.';
  static const owedNow = 'À remettre (tous mois confondus)';
  static const noSalesThisMonth = 'Aucune vente ce mois-ci.';
}
