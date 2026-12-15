-- =====================================================================
-- Torna a sua conta moderadora (quem aprova as aulas antes do feed).
--
-- Rode SÓ DEPOIS de criar a sua conta no app.
-- Troque o e-mail abaixo pelo que você usou no cadastro e clique em Run.
-- =====================================================================
insert into public.moderadores (usuario_id)
select id from auth.users where email = 'SEU-EMAIL-AQUI'
on conflict do nothing;

-- Conferência: deve aparecer o seu e-mail na lista.
select u.email as moderadora
from public.moderadores m
join auth.users u on u.id = m.usuario_id;
