# Our Trip Notebooks (POC)

A single-page travel journal: a shelf of cloth notebooks, one per trip. Tap a notebook to zoom it full screen and open the cover, swipe or drag to turn the pages, tap a photo to zoom and pan it, and close the notebook to watch it shrink back onto the shelf.

## Run it

It is plain HTML, CSS and JavaScript with no build step. Serve the folder with any static host:

```
python3 -m http.server 8000
# open http://localhost:8000
```

To put it online, upload the folder to Netlify, Vercel, GitHub Pages or Cloudflare Pages.

## Connect Cloudinary

1. In Cloudinary, open **Settings → Upload → Upload presets** and add a preset with signing mode **Unsigned**.
2. Either open the **Photo storage** button in the app and paste your cloud name and the preset name, or hard-code them at the top of the script in `index.html`:

   ```js
   const CLOUDINARY = { cloudName: 'your-cloud', uploadPreset: 'trip_notebooks', folder: 'trip-notebooks' };
   ```

Each photo uploads to `folder/<place>` with the tag `trip-<notebook id>`. Pages show it through `f_auto,q_auto,c_limit,w_1000`, and the zoom viewer uses `w_2400`.

Until Cloudinary is connected, photos are saved in the browser (IndexedDB) on that device only.

## What is stored where

- Notebook names, dates, notes, captions and photo URLs: `localStorage` in the browser.
- Photo files: Cloudinary, or IndexedDB as a fallback.

To share notebooks between two phones you would move the notebook list into a small backend or database (Supabase, Firebase, or Cloudinary's tag-based resource lists). The UI doesn't need to change.

## Files

- `index.html`: the whole app.
- `img/`: 25 illustrated placeholder photos for the sample notebooks (Manali, Udaipur, Shimla, Goa, Ladakh). You can delete them, along with the `SAMPLES` list in the script.
