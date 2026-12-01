import 'app_localizations.dart';

class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs() : super('es');

  @override
  String get appTitle => 'Kingdom Quest';
  @override
  String get welcomeTitle => 'Bienvenido al Reino';
  @override
  String get welcomeSubtitle => 'Aventuras reales para toda la familia';
  @override
  String get iAmParent => 'Soy Padre';
  @override
  String get iAmChild => 'Soy Hijo';
  @override
  String get language => 'Idioma';
  @override
  String get spanish => 'Español';
  @override
  String get english => 'English';
  @override
  String get continueButton => 'Continuar';
  @override
  String get cancel => 'Cancelar';
  @override
  String get save => 'Guardar';
  @override
  String get create => 'Crear';
  @override
  String get delete => 'Eliminar';
  @override
  String get back => 'Volver';
  @override
  String get parentDashboard => 'Panel del Reino';
  @override
  String get parentDashboardSubtitle => 'Guía las aventuras de tus hijos';
  @override
  String get myChildren => 'Mis Héroes';
  @override
  String get addChild => 'Agregar Héroe';
  @override
  String get noChildrenYet => 'Aún no hay héroes en tu reino';
  @override
  String get noChildrenHint =>
      'Crea el perfil de tu hijo para comenzar las misiones';
  @override
  String get createFirstChild => 'Crear primer héroe';
  @override
  String get createChildTitle => 'Nuevo Héroe';
  @override
  String get createChildSubtitle => 'Crea el perfil de tu hijo aventurero';
  @override
  String get childName => 'Nombre del héroe';
  @override
  String get childNameHint => 'Ej: Mateo';
  @override
  String get childPin => 'PIN de acceso (4 dígitos)';
  @override
  String get childPinHint => 'El hijo usará este PIN para entrar';
  @override
  String get chooseAvatar => 'Elige un avatar';
  @override
  String get childCreated => '¡Héroe creado con éxito!';
  @override
  String get level => 'Nivel';
  @override
  String get coins => 'Monedas';
  @override
  String get xp => 'XP';
  @override
  String get childLoginTitle => 'Acceso de Héroe';
  @override
  String get childLoginSubtitle =>
      'Selecciona tu perfil e ingresa tu PIN';
  @override
  String get enterPin => 'Ingresa tu PIN';
  @override
  String get wrongPin => 'PIN incorrecto. Intenta de nuevo.';
  @override
  String get selectProfile => 'Selecciona tu héroe';
  @override
  String get noProfilesAvailable => 'No hay perfiles disponibles';
  @override
  String get childHomeTitle => 'Tu Aventura';
  @override
  String get childHomeSubtitle => '¡El reino te espera!';
  @override
  String get questsComingSoon => 'Las misiones llegarán pronto';
  @override
  String get questsComingSoonHint =>
      'Tu padre preparará pergaminos de misión para ti';
  @override
  String get logout => 'Salir';
  @override
  String get settings => 'Ajustes';
  @override
  String get errorGeneric => 'Algo salió mal. Intenta de nuevo.';
  @override
  String get nameRequired => 'El nombre es obligatorio';
  @override
  String get pinRequired => 'El PIN debe tener 4 dígitos';
  @override
  String get pinMustBeDigits => 'Solo números permitidos';

  @override
  String get createQuestTitle => 'Nuevo Pergamino';
  @override
  String get createQuestSubtitle => 'Crea una misión para tu héroe';
  @override
  String get createQuestButton => 'Crear Misión';
  @override
  String get questTitle => 'Título de la misión';
  @override
  String get questTitleHint => 'Ej: Leer un capítulo';
  @override
  String get questDescription => 'Descripción';
  @override
  String get questDescriptionHint => 'Describe qué debe hacer el héroe';
  @override
  String get assignToHero => 'Asignar a';
  @override
  String get selectHeroFirst => 'Selecciona un héroe';
  @override
  String get questCategory => 'Categoría';
  @override
  String get questTitleRequired => 'El título es obligatorio';
  @override
  String get questCreated => '¡Misión creada!';
  @override
  String get xpReward => 'XP';
  @override
  String get coinReward => 'Monedas';
  @override
  String get myQuests => 'Mis Misiones';
  @override
  String get noQuestsYet => 'Aún no tienes misiones.\n¡Tu padre preparará una pronto!';
  @override
  String get questDetail => 'Detalle de misión';
  @override
  String get acceptQuest => 'Aceptar misión';
  @override
  String get submitEvidence => 'Enviar evidencia';
  @override
  String get sendEvidence => 'Enviar al reino';
  @override
  String get evidenceText => 'Cuéntale a tu padre qué hiciste';
  @override
  String get evidenceTextHint => 'Escribe tu experiencia...';
  @override
  String get evidenceRequired => 'Agrega texto o un archivo';
  @override
  String get evidenceSubmitted => '¡Evidencia enviada!';
  @override
  String get submitEvidenceTitle => 'Registrar aventura';
  @override
  String get addPhoto => 'Agregar foto';
  @override
  String get addAttachment => 'Agregar archivo';
  @override
  String get evidencePhoto => 'Foto';
  @override
  String get evidenceVideo => 'Video';
  @override
  String get evidenceFile => 'Archivo';
  @override
  String get evidenceAttachment => 'Adjunto';
  @override
  String get evidenceFileTooLarge => 'Archivo demasiado grande (máx. 50 MB)';
  @override
  String get evidencePdf => 'Documento PDF';
  @override
  String get viewEvidence => 'Ver evidencia';
  @override
  String get evidenceVideoUnavailable =>
      'No se pudo reproducir el video. Intenta abrirlo como archivo.';
  @override
  String get evidenceLabel => 'Evidencia del héroe';
  @override
  String get waitingParentReview => 'Esperando revisión del padre...';
  @override
  String get questApprovedMsg => '¡Misión aprobada! Ganaste recompensas.';
  @override
  String get questRejectedMsg => 'Misión rechazada. Puedes intentar de nuevo.';
  @override
  String get reviewQueue => 'Revisar misiones';
  @override
  String get noReviewsPending => 'No hay misiones por revisar';
  @override
  String get reviewQuest => 'Revisar misión';
  @override
  String get reviewComment => 'Comentario (opcional)';
  @override
  String get reviewCommentHint => 'Mensaje para tu héroe';
  @override
  String get approveQuest => 'Aprobar';
  @override
  String get rejectQuest => 'Rechazar';
  @override
  String get catSpiritual => 'Espiritual';
  @override
  String get catService => 'Servicio';
  @override
  String get catFamily => 'Familia';
  @override
  String get catHealth => 'Salud';
  @override
  String get catStudy => 'Estudio';
  @override
  String get catResponsibility => 'Responsabilidad';
  @override
  String get statusPending => 'Pendiente';
  @override
  String get statusAccepted => 'Aceptada';
  @override
  String get statusInReview => 'En revisión';
  @override
  String get statusApproved => 'Aprobada';
  @override
  String get statusRejected => 'Rechazada';

  @override
  String get rewardsCatalog => 'Recompensas';
  @override
  String get createRewardTitle => 'Nueva Recompensa';
  @override
  String get createRewardSubtitle => 'Define algo que tu héroe pueda ganar';
  @override
  String get createRewardButton => 'Crear Recompensa';
  @override
  String get rewardTitle => 'Título';
  @override
  String get rewardTitleHint => 'Ej: Helado, 30 min de videojuegos';
  @override
  String get rewardDescription => 'Descripción';
  @override
  String get rewardDescriptionHint => 'Detalles opcionales';
  @override
  String get rewardCost => 'Costo en monedas';
  @override
  String get chooseRewardIcon => 'Elige un icono';
  @override
  String get rewardTitleRequired => 'El título es obligatorio';
  @override
  String get rewardCreated => '¡Recompensa creada!';
  @override
  String get rewardShop => 'Mercado del Reino';
  @override
  String get availableRewards => 'Recompensas disponibles';
  @override
  String get noRewardsYet => 'Aún no hay recompensas.\nTu padre creará el catálogo pronto.';
  @override
  String get notEnoughCoins => 'No tienes suficientes monedas';
  @override
  String get redemptionRequested => '¡Canje solicitado! Espera a tu padre.';
  @override
  String get pendingRedemptions => 'Canjes pendientes';
  @override
  String get noPendingRedemptions => 'No hay canjes pendientes';
  @override
  String get myRedemptions => 'Mis canjes';
  @override
  String get noRedemptionsYet => 'Aún no has canjeado nada';
  @override
  String get redemptionPending => 'Pendiente';
  @override
  String get redemptionFulfilled => 'Entregada';
  @override
  String get redemptionCancelled => 'Cancelada';

  @override
  String get achievementsTitle => 'Salón de Logros';
  @override
  String get achievementsSubtitle => 'Desbloquea insignias completando misiones';
  @override
  String get myAchievements => 'Mis Logros';
  @override
  String get dailyStreak => 'Racha';
  @override
  String get streakShield => 'Escudo semanal';
  @override
  String get achievementFirstQuestTitle => 'Primera victoria';
  @override
  String get achievementFirstQuestDesc => 'Completa tu primera misión aprobada';
  @override
  String get achievementQuests5Title => 'Guerrero del reino';
  @override
  String get achievementQuests5Desc => 'Completa 5 misiones aprobadas';
  @override
  String get achievementQuests10Title => 'Campeón real';
  @override
  String get achievementQuests10Desc => 'Completa 10 misiones aprobadas';
  @override
  String get achievementStreak3Title => 'Llama encendida';
  @override
  String get achievementStreak3Desc => 'Mantén una racha de 3 días';
  @override
  String get achievementStreak7Title => 'Guardián fiel';
  @override
  String get achievementStreak7Desc => 'Mantén una racha de 7 días';
  @override
  String get achievementFirstFileTitle => 'Archivista';
  @override
  String get achievementFirstFileDesc => 'Envía tu primer archivo como evidencia';
  @override
  String get achievementFirstRedeemTitle => 'Primer tesoro';
  @override
  String get achievementFirstRedeemDesc => 'Canjea y recibe tu primera recompensa';

  @override
  String get redemptionLedger => 'Registro de Canjes';
  @override
  String get redemptionLedgerParentHint =>
      'Aquí quedan guardadas todas las recompensas canjeadas. Marca como entregada cuando se la des al hijo.';
  @override
  String get redemptionLedgerChildHint =>
      'Tus recompensas canjeadas quedan aquí para que no se olviden. Tu padre las entregará cuando estén juntos.';
  @override
  String get redemptionRequestedDate => 'Canjeada el';
  @override
  String get redemptionResolvedDate => 'Resuelta el';
  @override
  String get markDelivered => 'Marcar entregada';
  @override
  String get openRedemptionLedger => 'Ver registro de canjes';

  @override
  String get kingdomMascotName => 'Guardián del Reino';
  @override
  String get kingdomMascotGreeting1 => '¡Sigue así, valiente aventurero!';
  @override
  String get kingdomMascotGreeting2 => 'Cada misión te acerca a la gloria.';
  @override
  String get kingdomMascotGreeting3 => 'El reino confía en ti. ¡Adelante!';

  @override
  String get demoBannerTitle => 'Mundo de ejemplo cargado';
  @override
  String get demoBannerHeroes => 'Héroes de prueba:';
  @override
  String get demoBannerParent =>
      'Padre: hay misiones por revisar, recompensas y un canje pendiente de Mateo.';

  @override
  String get dailyQuestToggle => 'Misión diaria';
  @override
  String get dailyQuestToggleHint =>
      'Se renueva sola cada día. No tienes que crearla de nuevo.';
  @override
  String get dailyQuestBadge => 'Diaria';
  @override
  String get guildBoardTitle => 'Tablero del Gremio';
  @override
  String get guildBoardSubtitle => 'Tus misiones clavadas te esperan, héroe';
  @override
  String get guildBoardEmpty =>
      'No hay misiones activas.\nTu padre publicará nuevas pronto.';
  @override
  String get guildDailyQuests => 'Misiones del gremio';
  @override
  String get guildSpecialQuests => 'Misiones especiales';
  @override
  String get questHistory => 'Historial';

  @override
  String get heroJournalTitle => 'Diario del Héroe';
  @override
  String get experience => 'Experiencia';
  @override
  String get questRequirements => 'Requisitos';
  @override
  String get questDifficulty => 'Rango de dificultad';
  @override
  String get questRank => 'Rango';
  @override
  String get availableQuests => 'Misiones disponibles';
  @override
  String get questReward => 'Recompensa';

  @override
  String get visualTheme => 'Tema visual';
  @override
  String get visualThemeHint =>
      'PNG en assets/skins/custom/ y sonidos en assets/sounds/custom/. Mismos nombres.';

  @override
  String get parentManageDailyQuests => 'Misiones diarias del reino';
  @override
  String get parentActiveQuestsTitle => 'Misiones activas';
  @override
  String get parentNoDailyQuests =>
      'No hay misiones diarias. Créalas al publicar un pergamino con la opción "Misión diaria".';
  @override
  String get parentNoActiveQuests =>
      'No hay misiones activas en este momento.';

  @override
  String get questApprovedCelebration => '¡Misión aprobada!';
  @override
  String get questAcceptedCelebration => '¡Misión aceptada!';
  @override
  String get questAcceptedCelebrationHint =>
      'En guardia, valiente héroe. ¡Cumple tu deber!';

  @override
  String get redemptionRequestedCelebration => '¡Canje solicitado!';
  @override
  String get redemptionRequestedCelebrationHint =>
      'Tu padre revisará tu pedido pronto.';
  @override
  String get redemptionFulfilledCelebration => '¡Recompensa entregada!';
  @override
  String get achievementUnlockedCelebration => '¡Logro desbloqueado!';

  @override
  String get soundEffects => 'Efectos de sonido';
  @override
  String get soundEffectsHint =>
      'Usa los MP3 de assets/sounds/ (mismo tema que el visual).';
}
