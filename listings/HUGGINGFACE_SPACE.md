# Hugging Face Space

- Space: `iamnazzal/massar-moyenne-calculator` (static SDK), files in `packages/hf-space/` (index.html, style.css, app.js, core.js, README.md, LICENSE).
- Site link: README "Links" section `[Massar Service](https://waliyemassar.com/)` and the page footer link "Massar Service".
- Publish (after OK): `HF_TOKEN=... python3 -c "from huggingface_hub import HfApi; a=HfApi(); a.create_repo('iamnazzal/massar-moyenne-calculator', repo_type='space', space_sdk='static', exist_ok=True); a.upload_folder(folder_path='packages/hf-space', repo_id='iamnazzal/massar-moyenne-calculator', repo_type='space')"`
- Screenshot: store-graphics/web-calculator-1280x800.png
