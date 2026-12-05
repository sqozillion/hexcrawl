# Hexcrawl Tracker

A live hexcrawl map for a tabletop group. The GM edits the map; players open the page and follow along, with unexplored hexes hidden and GM notes never sent to their browsers.

- One page: `index.html` (no build step).
- Data and GM sign-in: Supabase (free plan).
- Hosting: GitHub Pages (free).

## One-time setup

1. **Database.** In Supabase, open **SQL Editor → New query**, paste all of `supabase/setup.sql`, and press **Run**.
2. **Sign-in links.** In Supabase, open **Authentication → URL Configuration**. Set **Site URL** to your Pages address (for example `https://YOUR-NAME.github.io/hexcrawl/`) and add the same address under **Redirect URLs**.
3. **Hosting.** In this repo on GitHub: **Settings → Pages → Build and deployment → Deploy from a branch**, branch `main`, folder `/ (root)`. On a free GitHub plan the repo must be public for this; the code holds no secrets (the publishable key is meant to be public, and the database rules protect the data).
4. **Sign in once.** Open the site, press **GM sign in**, enter your email, and click the link you receive.
5. **Make yourself GM.** Back in the SQL Editor, run (with your email):

   ```sql
   insert into public.gms (user_id) select id from auth.users where email = 'you@example.com' on conflict do nothing;
   ```

   Reload the site. The header should say **GM view**.
6. **Optional, recommended:** in **Authentication → Sign In / Providers → Email**, turn off **Allow new users to sign up**, so nobody else can create an account. (Strangers who sign in could never edit anyway, but this keeps the user list clean.)

To bring over a map from the Claude version: there, open **Map settings → Save backup file**; here, **Map settings → Load backup file**.

## Sharing with players

Send them the Pages link. They don't need an account. They see:

- **Unexplored** hexes as fog,
- **Visible** hexes with terrain, owner, landmarks, walls, rivers, roads and player notes (shaded as "seen from afar"),
- **Explored** hexes with all of the above.

GM notes live in a table only GMs can read, so they never reach a player's browser.

## Keeping the free database awake

Free Supabase projects pause after a week with no activity. `.github/workflows/keep-awake.yml` reads one row every three days to prevent that. GitHub turns off scheduled jobs in repos with no commits for 60 days; if that happens, re-enable it under the repo's **Actions** tab, or restore the project from the Supabase dashboard (no data is lost).

## Data model

| Table | Who can read | Who can write | Holds |
|---|---|---|---|
| `hexes_gm` | GMs | GMs | Full hex data, including GM notes |
| `hexes_pub` | Everyone | GMs | The player-safe copy of each revealed hex |
| `meta` | Everyone | GMs | Map settings (`cfg`) and the party token (`party`) |
| `gms` | Each GM their own row | Dashboard only | Which accounts are GMs |

## Credits

- 3D models: [KayKit Medieval Hexagon Pack](https://kaylousberg.itch.io/kaykit-medieval-hexagon) by Kay Lousberg, CC0 (`assets/kaykit/LICENSE.txt`). Only the models the tracker uses are included.
- Nature models: [Stylized Nature MegaKit](https://quaternius.com/packs/stylizednaturemegakit.html) (free Standard version) by Quaternius, CC0 (`assets/quaternius/LICENSE.txt`). Only the trees, bushes, grass and rocks the tracker uses are included, with textures downsized and normal maps dropped.
- 3D rendering: [three.js](https://threejs.org) r149, MIT (`vendor/three/LICENSE`), served from this repo so the 3D view doesn't depend on a CDN.
