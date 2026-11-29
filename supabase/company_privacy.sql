-- =====================================================
-- خصوصية الشركات: إخفاء رقم السجل التجاري ومسار مستنده وهاتف الشركة عن الزوار
-- يراها: صاحب الشركة، الإدارة، والباحث الذي قدّم على وظيفة للشركة (الهاتف والسجل)
-- شغّله مرة واحدة في Supabase > SQL Editor
-- =====================================================
revoke select on public.companies from anon, authenticated;
grant select (id, owner_id, name, location, about, status, reject_reason, verified_at,
              rating_avg, rating_count, apps_total, apps_responded, created_at)
  on public.companies to anon, authenticated;

create or replace function public.company_private(p_company uuid)
returns table(cr_number text, cr_doc_path text, phone text)
language sql stable security definer set search_path = public as $$
  select c.cr_number, c.cr_doc_path, c.phone from companies c
   where c.id = p_company and (
     c.owner_id = auth.uid() or is_admin()
     or exists (select 1 from applications a join jobs j on j.id = a.job_id
                where j.company_id = c.id and a.seeker_id = auth.uid()));
$$;

create or replace function public.admin_company_private()
returns table(id uuid, cr_number text, cr_doc_path text, phone text)
language sql stable security definer set search_path = public as $$
  select c.id, c.cr_number, c.cr_doc_path, c.phone from companies c where is_admin();
$$;

revoke execute on function public.company_private(uuid) from public, anon;
revoke execute on function public.admin_company_private() from public, anon;
grant execute on function public.company_private(uuid) to authenticated;
grant execute on function public.admin_company_private() to authenticated;
