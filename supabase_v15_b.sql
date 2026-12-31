-- PASO B (cuando ya nadie dependa de la v1.4). Cierra la escritura directa del ranking.
-- Impacto: la v1.4 deja de subir puntajes (sigue jugando y leyendo la tabla).
revoke insert, update on public.scores from anon, authenticated;
drop policy if exists "crear mi puntaje" on public.scores;
drop policy if exists "editar mi puntaje" on public.scores;
-- Opcional, revisar antes: puntajes que no salen de partidos reales
-- select * from public.scores where points <> wins * 3 + losses or points > 3000;
