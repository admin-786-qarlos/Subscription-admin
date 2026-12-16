# Module 1 Setup (Roman Urdu)

Laptop/PC use karein. Dashboard ke button names kabhi kabhi thore badal jate hain.

## 1. GitHub
1. github.com par nayi repository banayein: `subscription-admin`, **Private**.
2. ZIP extract karein. "Add file > Upload files" se folder ke ANDAR ki sari cheezein drag karein, phir Commit.

## 2. D1 database
1. dash.cloudflare.com > Storage & Databases > D1 > Create. Naam: `subadmin-db`.
2. Database kholein > Console. `migrations/001_init.sql` ka pura text paste karke Execute.
3. Tables mein 12 tables nazar aani chahiye. Error aaye to ek ek CREATE statement chalayein.
4. Yeh file dobara mat chalayein.

## 3. Pages project
1. Workers & Pages > Create > Pages > Import a Git repository ("Looking to deploy Pages?" wala link ho to us par click karein).
2. Framework: None. Build command: khali. Output directory: `public`. Deploy.

## 4. D1 binding
Project > Settings > Bindings > Add > D1 database. Variable name: `DB` (bilkul yehi). Database: `subadmin-db`.

## 5. Secrets
1. Browser mein F12 > Console. Yeh line chalayein (Chrome kahe to pehle `allow pasting` likhein):

       btoa(String.fromCharCode(...crypto.getRandomValues(new Uint8Array(32))))

2. Jo text aaye (quotes ke baghair) woh ENCRYPTION_KEY hai. Line dobara chalayein, naya text SESSION_SECRET hai.
3. Project > Settings > Variables and Secrets > Add. Type: **Secret**, Environment: Production.
   - `ENCRYPTION_KEY` = YOUR_SECRET_HERE
   - `SESSION_SECRET` = YOUR_SECRET_HERE
4. Deployments > latest > Retry deployment (binding aur secrets tabhi lagte hain).

## 6. ENCRYPTION_KEY ka backup (BOHOT ZAROORI)
- Key gum hui to save kiye hue passwords KABHI wapas nahi aayenge.
- Copy 1: password manager (Bitwarden waghera) mein.
- Copy 2: kaghaz par likh kar ghar mein mehfooz jagah. O/0 aur l/1 saaf likhein.
- WhatsApp, email, GitHub, chat ya screenshot mein kabhi na rakhein. Database backup ke sath bhi na rakhein.
- Data save hone ke baad key change na karein. Cloudflare secret dobara nahi dikhata.

## 7. Cloudflare Access (email code)
1. Zero Trust kholein. Pehli dafa team name aur Free plan select karein (card maang sakta hai).
2. Integrations > Identity providers mein **One-time PIN** add karein (agar pehle se nahi).
3. Pages project > Settings > General > **Enable access policy**. Yeh sirf preview links lock karta hai.
4. "Manage" se woh application kholein. Public hostname mein `*` hata kar `project-name.pages.dev` wali entry banayein aur Save.
5. Project > Settings > General mein "Enable access policy" dobara on karein, taake previews bhi lock rahein.
6. Zero Trust > Access controls > Applications: dono applications mein policy Allow > Include > **Emails** > apni email.
7. Custom domain lagayein to us ke liye alag application banayein.

## 8. Staff email add / remove
- Add: Access controls > Applications > (app) > Policies > Include > Emails mein staff ki email likhein > Save. Dono applications mein (ya ek reusable policy dono par lagayein).
- Remove: email hatayein, aur us user ke active sessions revoke karein.
- Access sirf darwaza hai. Panel ka apna username/password Module 2 mein banega.
