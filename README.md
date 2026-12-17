# Interpretations 2026 — SMI Projects Exhibition microsite

A single static page (`index.html`) with its images, posters, portraits and fonts.
No build step: any static host can serve this folder as it is.

```
index.html            the whole site (markup, styles, script and content)
assets/               logos, poster layers (assets/pst), textures
photos/               facilitator portraits (480 px square, webp)
fonts/                Abolition + Acumin Variable (check the licences before going public)
supabase/schema.sql   database tables, read-only public access, media bucket
supabase/seed.sql     every show, project, journey, studio and facilitator on the site today
```

## 1. Put it in a Git repository

```bash
cd interpretations-2026
git init
git add .
git commit -m "Interpretations 2026 microsite"
git branch -M main
git remote add origin https://github.com/<you>/interpretations-2026.git
git push -u origin main
```

## 2. Publish it (pick one)

- **Vercel or Netlify:** "Add new project" → import the GitHub repo → framework preset *Other*,
  no build command, output directory `.` → Deploy. Every `git push` redeploys.
- **Cloudflare Pages:** Workers & Pages → Create → Pages → connect the repo, no build command, output `/`.
- **GitHub Pages:** repo Settings → Pages → Deploy from branch → `main` / root.

Then add your own domain (e.g. `interpretations.smi.edu.in`) in the host's Domains settings and
create the DNS record it shows you.

## 3. Supabase (already set up)

Project **Interpretations 2026** (ref `afgctkbzyojxpfnhphia`, Mumbai) already holds every show, project,
facilitator and cluster, and `index.html` already points at it (`SB_URL` / `SB_KEY` near the top of the page).
Once the site is on your own host it reads its content from the database; if the database can't be
reached it falls back to the content built into the page. To set up a fresh copy elsewhere:

1. Create a project at supabase.com.
2. SQL Editor → run `supabase/schema.sql`, then `supabase/seed.sql`.
3. Storage → bucket `media`: upload portraits and process pictures, and put their public URLs in
   `facilitators.photo_path` / `projects.process_images`.
4. Project Settings → API: copy the **Project URL** and the **anon public key**. The anon key is
   safe in the browser because the tables only allow reading (row level security).

To make the page read from Supabase instead of its built-in lists, load the client and fetch
before the page renders its lists:

```html
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script>
  const sb = supabase.createClient("https://YOUR-PROJECT.supabase.co", "YOUR-ANON-KEY");
  const { data: projects } = await sb
    .from("projects")
    .select("*, project_facilitators(sort, facilitators(name, practice, photo_path)), project_clusters(cluster_id)")
    .order("number");
  // map rows to the P / J / L arrays the page already uses, then render
</script>
```

Editors then change titles, briefs, facilitators and pictures in the Supabase Table Editor,
and the live site picks the changes up on the next page load.

## Before launch

- Abolition is the *Test* font file: buy a web licence and swap in the full font.
- Set the "Navigate the exhibition" link (`NAV_URL` in `index.html`) to the navigation app.
