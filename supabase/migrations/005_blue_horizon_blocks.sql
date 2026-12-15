insert into public.customers (customer_id, full_name, customer_type)
select
    'AS-CUS-BLUE-HORIZON-' || upper(substr(gen_random_uuid()::text, 1, 8)),
    'Blue Horizon',
    'Commercial'
where not exists (
    select 1
    from public.customers
    where lower(btrim(full_name)) = 'blue horizon'
);

create table if not exists public.customer_blocks (
    id uuid primary key default gen_random_uuid(),
    customer_id uuid not null references public.customers(id) on delete cascade,
    block_number integer not null check (block_number between 1 and 5),
    contact_person text,
    phone text,
    email text,
    address text,
    suburb text,
    city text,
    province text,
    postal_code text,
    notes text,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    unique (customer_id, block_number)
);

create index if not exists idx_customer_blocks_customer
    on public.customer_blocks(customer_id, block_number);

alter table public.customer_blocks enable row level security;

drop policy if exists app_customer_blocks_all on public.customer_blocks;
create policy app_customer_blocks_all on public.customer_blocks
for all to authenticated
using (public.app_current_role() in ('ADMIN', 'OFFICE_ADMIN'))
with check (
    public.app_current_role() in ('ADMIN', 'OFFICE_ADMIN')
    and exists (select 1 from public.customers as c where c.id = customer_blocks.customer_id)
);

grant select, insert, update, delete on public.customer_blocks to authenticated;

insert into public.customer_blocks (customer_id, block_number)
select c.id, block_number
from public.customers as c
cross join generate_series(1, 5) as blocks(block_number)
where lower(btrim(c.full_name)) = 'blue horizon'
on conflict (customer_id, block_number) do nothing;
