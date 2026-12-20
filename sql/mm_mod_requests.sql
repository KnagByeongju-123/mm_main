-- mm_main 수정요청 게시판 v2.0 준비
-- 실행 위치: Supabase 프로젝트 ETC (jgvikmakenpllwxwdugk) 의 SQL Editor — 통째로 붙여넣고 실행
-- 여러 번 실행해도 안전하다. 그림 저장소(mes-attach)는 이 프로젝트에 이미 있어 그대로 쓴다.
-- SCM_Smart 게시판 표(mod_requests)와 글이 섞이지 않도록 표를 따로 둔다.

create table if not exists public.mm_mod_requests (
  req_id      bigserial primary key,
  req_date    date default current_date,
  requester   text,
  module      text,
  screen      text,
  category    text default '수정',
  priority    text default '보통',
  title       text,
  content     text,
  images      text,                       -- 첨부 이미지 주소 목록 (JSON 배열)
  status      text default '접수',         -- 접수 · 검토 · 진행 · 완료 · 보류
  reply       text,
  replied_at  timestamptz,
  created_at  timestamptz default now(),
  updated_at  timestamptz default now()
);

alter table public.mm_mod_requests enable row level security;
drop policy if exists "mm_mod_requests_all" on public.mm_mod_requests;
create policy "mm_mod_requests_all" on public.mm_mod_requests for all using (true) with check (true);
grant select, insert, update, delete on public.mm_mod_requests to anon, authenticated;
grant usage, select on sequence public.mm_mod_requests_req_id_seq to anon, authenticated;

notify pgrst, 'reload schema';
