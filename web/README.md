# UI Toolkit browser demo

Start with the sample list and open To Confirm. The transpiled toolkit
uses a temporary database in this tab. Reload to reset the session.
SAP-specific services such as DDIC search helps need a real backend.

Adapted from the Admin Cockpit browser demo (MIT). Run from web/.

```sh
npm ci
npm run build
npx playwright install chromium
npm test
npm run serve
```

The Pages workflow builds and tests every pull request. To publish, enable
GitHub Actions as the repository Pages source and run the workflow manually
from main. Verify the deployed sample list at /ui-toolkit/ afterwards.
