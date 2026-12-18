-- Run against the newly created Supabase database. Metadata only.
BEGIN READ ONLY;
DO $$
DECLARE
  t text;
  n int;
BEGIN
  FOREACH t IN ARRAY ARRAY['todos','folders','notes','note_todo_links','user_settings'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE oid=to_regclass('public.'||t) AND relrowsecurity) THEN
      RAISE EXCEPTION 'Table missing or RLS disabled: %', t;
    END IF;
    SELECT count(DISTINCT cmd) INTO n FROM pg_policies WHERE schemaname='public' AND tablename=t AND cmd IN ('SELECT','INSERT','UPDATE','DELETE');
    IF n<>4 THEN RAISE EXCEPTION 'Missing policy for %',t; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname='supabase_realtime' AND schemaname='public' AND tablename=t) THEN
      RAISE EXCEPTION 'Missing realtime publication for %',t;
    END IF;
    IF t<>'note_todo_links' AND NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgrelid=to_regclass('public.'||t) AND tgname=t||'_lww_guard_trg' AND tgenabled <> 'D') THEN
      RAISE EXCEPTION 'Missing timestamp guard for %',t;
    END IF;
    RAISE NOTICE 'Checked public.%',t;
  END LOOP;
  FOREACH t IN ARRAY ARRAY['upsert_todo','upsert_folder','upsert_note','upsert_user_settings','lww_updated_at_guard'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_proc WHERE pronamespace='public'::regnamespace AND proname=t) THEN
      RAISE EXCEPTION 'Missing function %', t;
    END IF;
  END LOOP;
END $$;
ROLLBACK;
