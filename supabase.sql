-- Core multi-tenant schema
create table if not exists tenants (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  plan text not null default 'basic',
  stripe_customer_id text,
  created_at timestamptz default now()
);

create table if not exists users (
  id uuid primary key default gen_random_uuid(),
  email text unique not null,
  role text default 'owner',
  created_at timestamptz default now()
);

create table if not exists tenant_members (
  tenant_id uuid references tenants(id) on delete cascade,
  user_id uuid references users(id) on delete cascade,
  role text default 'admin',
  primary key (tenant_id, user_id)
);

create table if not exists businesses (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid references tenants(id) on delete cascade,
  name text not null,
  timezone text not null default 'America/New_York',
  phone text,
  email text,
  hours jsonb default '{}'::jsonb,
  slot_minutes int not null default 30,
  double_book boolean not null default false,
  created_at timestamptz default now()
);

create table if not exists departments (
  id uuid primary key default gen_random_uuid(),
  business_id uuid references businesses(id) on delete cascade,
  name text not null,
  extension text,
  notify_email text,
  notify_sms text,
  keywords text[] default '{}',
  priority int default 100
);

create table if not exists faqs (
  id uuid primary key default gen_random_uuid(),
  business_id uuid references businesses(id) on delete cascade,
  question text not null,
  answer text not null
);

create table if not exists services (
  id uuid primary key default gen_random_uuid(),
  business_id uuid references businesses(id) on delete cascade,
  name text not null,
  description text,
  price_range text
);

create table if not exists contacts (
  id uuid primary key default gen_random_uuid(),
  business_id uuid references businesses(id) on delete cascade,
  name text,
  phone text,
  email text,
  created_at timestamptz default now()
);

create table if not exists calls (
  id uuid primary key default gen_random_uuid(),
  business_id uuid references businesses(id) on delete cascade,
  from_number text,
  to_number text,
  status text,
  twilio_call_sid text,
  intent text,
  transcript text,
  duration_seconds int,
  created_at timestamptz default now()
);

create table if not exists messages (
  id uuid primary key default gen_random_uuid(),
  business_id uuid references businesses(id) on delete cascade,
  direction text check (direction in ('inbound','outbound')),
  channel text check (channel in ('sms','chat','voice')),
  from_identity text,
  to_identity text,
  body text,
  call_id uuid references calls(id) on delete set null,
  created_at timestamptz default now()
);

create table if not exists appointments (
  id uuid primary key default gen_random_uuid(),
  business_id uuid references businesses(id) on delete cascade,
  contact_id uuid references contacts(id) on delete set null,
  service text,
  start_time timestamptz,
  end_time timestamptz,
  status text default 'booked',
  notes text,
  created_at timestamptz default now()
);

create table if not exists usage_aggregates (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid references tenants(id) on delete cascade,
  period_start date,
  period_end date,
  minutes_used int default 0,
  sms_count int default 0,
  created_at timestamptz default now()
);

create index if not exists appt_time_idx on appointments (business_id, start_time, end_time);
