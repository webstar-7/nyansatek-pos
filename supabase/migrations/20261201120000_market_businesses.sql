-- Restaurants tab (nyansatek.food) and Shops tab (nyansatek.store): every listed business with at least one item.
create or replace function public.market_businesses(p_vertical text)
returns table (slug text, name text, tagline text, logo_url text, items bigint, is_open boolean, opens_at text)
language sql stable security definer set search_path = '' as $$
  select s.store_slug, coalesce(s.store_name, o.business_name), s.store_tagline, s.logo_url,
         (select count(*) from public.products p where p.org_id = o.id and p.list_on_market and (p.price > 0 or o.vertical = 'food')),
         public.shop_is_open(o.id), to_char(s.opens_at, 'HH24:MI')
  from public.organizations o join public.shop_online_settings s on s.org_id = o.id
  where o.vertical = case when p_vertical = 'food' then 'food' else 'shop' end
    and public.shop_market_live(o.id)
    and exists (select 1 from public.products p where p.org_id = o.id and p.list_on_market and (p.price > 0 or o.vertical = 'food'))
  order by 2
$$;
grant execute on function public.market_businesses(text) to anon, authenticated;
