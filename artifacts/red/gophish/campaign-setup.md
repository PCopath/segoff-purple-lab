# GoPhish kampanyası — 5 parça (5.3)

Panel: `https://192.168.4.155:3333` · kullanıcı `admin` (ilk şifre terminalde basılır).
**Sıra:** Sending Profile → Landing Page → Email Template → Users & Groups → Campaign.

## 1) Sending Profile  (Sending Profiles > New Profile)
- **Lab (önerilen):** `temp-mail.org`'dan tek kullanımlık kutu; veya kendi test SMTP'in.
- **Gmail:** Google hesabında **App Password** üret (https://myaccount.google.com/apppasswords),
  Host: `smtp.gmail.com:587`, kullanıcı/parola = App Password.
  > ⚠️ Gerçek SMTP kimlik bilgisini repoya koyma; `secrets.local`'a yaz (`.gitignore`'da).
- **Send Test Email** ile doğrula.

## 2) Landing Page  (Landing Pages > New)
- **Önerilen (etik):** `landing-educational.html` içeriğini yapıştır — phishing farkındalık sayfası.
  Raporda "farkındalık mesajı" olarak güzel durur.
- Import Site ile klonlama mümkündür ama gerçek kurum taklidi **yapma** (etik + kapsam).
- "Capture Submitted Data" istersen aç (lab içi; kurbanın kendi test verisi).

## 3) Email Template  (Email Templates > New)
- `email-template.html` içeriğini yapıştır. Konu: lab senaryosu (ör. "IT Güvenlik Güncellemesi").
- **Zararlı ek:** `.xlsm` (makrolu) dosyayı **Add Files** ile ekle.
- GoPhish değişkenleri: `{{.FirstName}}`, `{{.URL}}`, `{{.Tracker}}` → açılma/tıklama takibi.

## 4) Users & Groups  (Users & Groups > New Group)
- Hedef = **kurban lab kullanıcısının e-postası** (kendi test adresin). Gerçek kişi ekleme.

## 5) Campaign  (Campaigns > New Campaign)
- Yukarıdaki 4 parçayı birleştir → **Launch**.
- İstatistik: **Email Sent / Opened / Clicked / Submitted Data** → **ekran görüntüsü rapora**.

**Kanıt:** `evidence/red/53-gophish-campaign.png`, `54-email-received-victim.png`
