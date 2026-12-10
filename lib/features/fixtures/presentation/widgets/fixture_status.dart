String fixtureStatusLabel(String status) => switch (status) {
  'SCHEDULED' || 'TIMED' => 'Programado',
  'IN_PLAY' => 'En juego',
  'PAUSED' => 'Descanso',
  'FINISHED' => 'Finalizado',
  'SUSPENDED' => 'Suspendido',
  'POSTPONED' => 'Aplazado',
  'CANCELLED' => 'Cancelado',
  'AWARDED' => 'Resuelto por reglamento',
  _ => status.replaceAll('_', ' '),
};
