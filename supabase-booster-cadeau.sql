-- Booster cadeau : jamais en vente, offert par message ; il donne 1 carte tirée au hasard parmi les 4 du booster.
-- À exécuter une fois dans Supabase → SQL Editor (après les scripts des boosters, des variantes et des récompenses).

-- 1. Les boosters savent s’ils sont des boosters cadeau
alter table public.boosters add column if not exists cadeau boolean not null default false;
alter table public.boosters add column if not exists choix int not null default 0;

create or replace function public.admin_maj_contenu(p_variantes jsonb, p_boosters jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  if not est_admin() then raise exception 'Réservé à l’administrateur.'; end if;
  delete from catalogue_variantes where true;
  insert into catalogue_variantes (variante, carte, rarete)
  select v.key, v.value ->> 'carte', coalesce(k.rarete, 'rare')
  from jsonb_each(coalesce(p_variantes, '{}'::jsonb)) v left join catalogue k on k.carte = v.value ->> 'carte'
  where v.value ->> 'carte' is not null;
  delete from boosters where true;
  insert into boosters (id, nom, actif, cartes, variantes, cadeau, choix)
  select b.key, left(coalesce(b.value ->> 'nom', 'Booster'), 60),
         coalesce((b.value ->> 'actif')::boolean, true) and not coalesce((b.value ->> 'cadeau')::boolean, false),
         case when jsonb_typeof(b.value -> 'cartes') = 'array' then b.value -> 'cartes' else '[]'::jsonb end,
         case when jsonb_typeof(b.value -> 'variantes') = 'array' then b.value -> 'variantes' else '[]'::jsonb end,
         coalesce((b.value ->> 'cadeau')::boolean, false),
         case when coalesce((b.value ->> 'cadeau')::boolean, false) then 4 else 0 end
  from jsonb_each(coalesce(p_boosters, '{}'::jsonb)) b;
  return jsonb_build_object('variantes', (select count(*) from catalogue_variantes), 'boosters', (select count(*) from boosters));
end $$;
grant execute on function public.admin_maj_contenu(jsonb, jsonb) to authenticated;

-- 2. Ouvrir un booster cadeau : consomme le paquet offert, tire 1 carte au hasard parmi celles du booster
--    (chance égale pour chacune) et l’ajoute directement à la collection.
drop function if exists public.choisir_carte_cadeau(text, int);
drop table if exists public.paquets_choix;
create or replace function public.ouvrir_booster_cadeau(p_booster text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare u uuid := auth.uid(); b boosters; possibles jsonb; x text; gain int; rar text;
begin
  if u is null then raise exception 'Connexion requise.'; end if;
  select * into b from boosters where id = p_booster and cadeau;
  if not found then raise exception 'Ce booster cadeau n’existe pas.'; end if;
  select coalesce(jsonb_agg(ident), '[]'::jsonb) into possibles from (
    select k.carte as ident from catalogue k where k.carte in (select jsonb_array_elements_text(b.cartes))
    union all
    select 'v:' || v.variante from catalogue_variantes v where v.variante in (select jsonb_array_elements_text(b.variantes))) p;
  if jsonb_array_length(possibles) = 0 then raise exception 'Ce booster est vide.'; end if;
  update paquets_offerts set nb = paquets_offerts.nb - 1 where joueur = u and type = 'b:' || p_booster and paquets_offerts.nb > 0;
  if not found then
    perform noter_alerte(u, 'paquet_offert_inexistant', 'forte', jsonb_build_object('type', 'b:' || p_booster));
    raise exception 'Vous n’avez pas ce booster cadeau.';
  end if;
  x := possibles ->> floor(random() * jsonb_array_length(possibles))::int;
  if x like 'v:%' then
    insert into variantes_joueur (joueur, variante) values (u, substr(x, 3)) on conflict do nothing;
    if not found then
      select rarete into rar from catalogue_variantes where variante = substr(x, 3);
      gain := coalesce((reglage('encre_recyclage') ->> coalesce(rar, 'rare'))::int, 20);
      update profils set encre = encre + gain where id = u;
      x := 'v+:' || substr(x, 3);
    end if;
  else
    perform ajouter_carte(u, x, 1);
  end if;
  return jsonb_build_array(x);
end $$;
grant execute on function public.ouvrir_booster_cadeau(text) to authenticated;
