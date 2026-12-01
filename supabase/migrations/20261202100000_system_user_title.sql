-- A display title that sits on top of a user's role.
--
-- The CEO asked to be shown as "CEO" rather than "Owner". The obvious move —
-- renaming the owner role, or adding 'ceo' to the role CHECK — is the wrong
-- one, twice over:
--
--   1. Four accounts currently hold 'owner' (the CEO, the manager-director
--      and two belonging to the developer). Relabelling the role would call
--      all four of them CEO.
--   2. role is the permission key. Every RLS policy in this database is
--      written as current_role_in(ARRAY['owner', ...]), and the expenses
--      module, settings, user management and the POS grants all turn on that
--      exact string. Changing a user's role to 'ceo' would silently remove
--      every permission they have — the account would still log in and would
--      simply find most of the application missing.
--
-- So title is presentation only. It never participates in an access check.
-- role stays 'owner' and the CEO keeps exactly the permissions he has today.

ALTER TABLE public.system_users
  ADD COLUMN IF NOT EXISTS title TEXT;

COMMENT ON COLUMN public.system_users.title IS
  'Optional display title shown instead of the role label (e.g. "CEO"). Presentation only — permissions are driven by role, never by this.';

-- The one person this was asked for. Everyone else keeps their role label.
UPDATE public.system_users
SET title = 'CEO'
WHERE lower(email) = 'khalid.engineer50@yahoo.com'
  AND deleted_at IS NULL
  AND title IS DISTINCT FROM 'CEO';

-- Verify after running:
-- SELECT full_name, email, role, title FROM system_users
--   WHERE deleted_at IS NULL ORDER BY role, full_name;
--   -> Khalid Saeed should read role=owner, title=CEO; everyone else title=NULL
