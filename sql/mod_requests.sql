-- 수정요청 게시판 v2.0 (iptk 방식) 준비 — Supabase SQL Editor 에 통째로 붙여넣고 한 번 실행
-- 여러 번 실행해도 안전하다 (이미 있는 것은 건너뛴다).

-- 1) 수정요청 표
create table if not exists public.mod_requests (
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

alter table public.mod_requests enable row level security;
drop policy if exists "mod_requests_all" on public.mod_requests;
create policy "mod_requests_all" on public.mod_requests for all using (true) with check (true);
grant select, insert, update, delete on public.mod_requests to anon, authenticated;
grant usage, select on sequence public.mod_requests_req_id_seq to anon, authenticated;

-- 2) 예전 게시판(board_post) 글 옮기기 — 공지 글은 빼고, 한 번만
insert into public.mod_requests (req_date, requester, module, category, title, content, status, created_at)
select (b.created_at at time zone 'Asia/Seoul')::date, b.author, b.module,
       case b.category when '버그' then '오류' when '개선' then '추가' when '기타' then '문의' else '수정' end,
       b.title, b.content,
       case b.status when '대기' then '접수' when '진행중' then '진행' else b.status end,
       b.created_at
from public.board_post b
where b.category <> '공지'
  and not exists (select 1 from public.mod_requests);

-- 3) 그림 저장소 (캡쳐 이미지 첨부용, 공개 읽기)
insert into storage.buckets (id, name, public)
values ('mes-attach', 'mes-attach', true)
on conflict (id) do nothing;
drop policy if exists "mes_attach_read"   on storage.objects;
drop policy if exists "mes_attach_upload" on storage.objects;
create policy "mes_attach_read"   on storage.objects for select using (bucket_id = 'mes-attach');
create policy "mes_attach_upload" on storage.objects for insert with check (bucket_id = 'mes-attach');

notify pgrst, 'reload schema';
