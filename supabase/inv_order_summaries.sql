-- Separate saved order-summary records for the Sexy Dust Inventory Order Summary Maker.
-- This table is intentionally independent of inv_stock_movements and inv_products stock values.
create table public.inv_order_summaries (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references auth.users(id) on delete cascade,
  customer_name text not null default '',
  summary_note text not null default '',
  summary_date date not null default current_date,
  items jsonb not null default '[]'::jsonb,
  subtotal numeric(12,2) not null default 0 check (subtotal >= 0),
  discount_amount numeric(12,2) not null default 0 check (discount_amount >= 0),
  shipping_fee numeric(12,2) not null default 0 check (shipping_fee >= 0),
  grand_total numeric(12,2) not null default 0 check (grand_total >= 0),
  created_at timestamptz not null default now()
);
alter table public.inv_order_summaries enable row level security;
revoke all on table public.inv_order_summaries from anon, authenticated;
grant select, insert, update, delete on table public.inv_order_summaries to authenticated;
create policy "Inventory users can read own order summaries"
  on public.inv_order_summaries for select to authenticated
  using ((select auth.uid()) = created_by);
create policy "Inventory users can create own order summaries"
  on public.inv_order_summaries for insert to authenticated
  with check ((select auth.uid()) = created_by);
create policy "Inventory users can update own order summaries"
  on public.inv_order_summaries for update to authenticated
  using ((select auth.uid()) = created_by)
  with check ((select auth.uid()) = created_by);
create policy "Inventory users can delete own order summaries"
  on public.inv_order_summaries for delete to authenticated
  using ((select auth.uid()) = created_by);
