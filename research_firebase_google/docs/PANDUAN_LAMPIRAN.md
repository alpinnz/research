# 📘 Panduan Penggunaan Dokumen untuk Laporan Riset

**Untuk:** Lampiran Riset Firebase Google Sign-In (Android & Web)  
**Tanggal:** 2 Desember 2025  
**Status:** ✅ SIAP DILAMPIRKAN

---

## 🎯 Dokumen Apa yang Harus Dilampirkan?

### Opsi 1: Lampiran Minimal (DIREKOMENDASIKAN)
Untuk laporan riset formal, lampirkan **3 dokumen ini**:

#### 1. 📄 LAPORAN_RISET.md
- **Ukuran:** ~16 KB
- **Isi:** Laporan akademis lengkap dengan 10 bab
- **Gunakan untuk:** Lampiran utama riset Anda

#### 2. 📋 LAMPIRAN_TEKNIS.md
- **Ukuran:** ~15 KB
- **Isi:** Tabel lampiran, diagram flow, perbandingan metode
- **Gunakan untuk:** Dokumentasi teknis dan referensi

#### 3. 📝 EXPERIMENT_LOGS.md  
- **Ukuran:** ~13 KB
- **Isi:** Log real dari eksperimen dengan error cases
- **Gunakan untuk:** Bukti empiris testing

**Total:** ~44 KB, lengkap untuk mendukung riset Anda

---

### Opsi 2: Lampiran Lengkap (OPSIONAL)
Jika ingin dokumentasi maksimal, tambahkan:

#### 4. 📊 RINGKASAN_EKSEKUTIF.md
- **Ukuran:** ~5 KB
- **Isi:** Summary 4 halaman untuk quick reference

#### 5. 📑 INDEX.md
- **Ukuran:** ~6 KB
- **Isi:** Daftar isi semua dokumentasi

---

## 📋 Apa Isi Setiap Dokumen?

### LAPORAN_RISET.md (Dokumen Utama)

**Struktur 10 Bab:**

1. **Abstrak** - Ringkasan penelitian
2. **Latar Belakang** - Motivasi dan rumusan masalah
3. **Landasan Teori** - Firebase Auth, OAuth 2.0, Google Sign-In
4. **Metodologi** - Tools, dependencies, pendekatan
5. **Implementasi** - Code lengkap Web & Android
6. **Hasil Penelitian** - Log eksperimen success & error
7. **Analisis** - Perbandingan platform, OAuth flow
8. **Kesimpulan** - Temuan, best practices, rekomendasi
9. **Referensi** - Dokumentasi resmi Flutter, Firebase, Google
10. **Lampiran** - Project structure, code snippets

**Kelebihan:**
✅ Format akademis formal  
✅ Metodologi penelitian jelas  
✅ Implementasi detail dengan code  
✅ Analisis mendalam  
✅ Referensi valid  

---

### LAMPIRAN_TEKNIS.md (Dokumentasi Teknis)

**Isi:**

**Tabel Lampiran yang Harus Ada:**
1. Kode Sumber MWE
2. Konfigurasi Firebase
3. Log Pengujian & Error
4. Diagram Flow Autentikasi
5. Tabel Perbandingan Metode Login
6. Daftar Referensi Resmi

**Diagram Flow:**
- Flow Android (Native Google Play Services)
- Flow Web (Popup & Redirect)

**Tabel Perbandingan:**
- Web Popup vs Web Redirect vs Android Native
- Aspek: Deskripsi, Kelebihan, Kekurangan, Batasan, Risiko, Mitigasi
- Rekomendasi implementasi untuk setiap platform

**Kelebihan:**
- Dokumentasi terstruktur
- Referensi lengkap
- Diagram sequence
- Decision matrix

---

### EXPERIMENT_LOGS.md (Bukti Empiris)

**Isi:**

**Log Success (5 skenario):**
1. Web Popup Authentication
2. Web Redirect Authentication  
3. Mobile Android Authentication
4. Auth State Monitoring
5. Sign Out Flow

**Log Error (3 kasus):**
1. Popup Blocked by Browser
2. Android ApiException 12500 (SHA fingerprint)
3. Web ClientID Not Set

**Setiap log mencakup:**
- Timestamp
- Error message lengkap
- Root cause analysis
- Solution dengan command/code
- Referensi dokumentasi

**Kelebihan:**
- Real error messages  
- Tested solutions  
- Command line examples  
- Link ke GitHub issues  

---

## 🚀 Cara Submit Dokumen

### Cara 1: PDF (PALING UMUM)

**Menggunakan Pandoc (Command Line):**
```bash
cd docs

# Convert LAPORAN_RISET.md ke PDF
pandoc LAPORAN_RISET.md -o Lampiran_A_Laporan_Riset.pdf \
  --pdf-engine=xelatex \
  -V geometry:margin=1in

# Convert LAMPIRAN_TEKNIS.md ke PDF  
pandoc LAMPIRAN_TEKNIS.md -o Lampiran_B_Lampiran_Teknis.pdf \
  --pdf-engine=xelatex \
  -V geometry:margin=1in

# Convert EXPERIMENT_LOGS.md ke PDF  
pandoc EXPERIMENT_LOGS.md -o Lampiran_C_Experiment_Logs.pdf \
  --pdf-engine=xelatex \
  -V geometry:margin=1in
```

**Menggunakan VS Code:**
1. Install extension: "Markdown PDF"
2. Buka file .md
3. Klik kanan → "Markdown PDF: Export (pdf)"

**Menggunakan Typora:**
1. Buka file .md di Typora
2. File → Export → PDF

---

### Cara 2: Print Langsung

1. Render Markdown di GitHub/GitLab
2. Print halaman web (Ctrl+P / Cmd+P)
3. Save as PDF atau print langsung
4. Jilid sebagai lampiran

---

### Cara 3: Submit File .md Langsung

Jika sistem penerimaan support Markdown:
```bash
# Buat ZIP file
cd docs
zip riset_firebase_google.zip LAPORAN_RISET.md EXPERIMENT_LOGS.md

# Atau submit langsung file .md
```

---

### Cara 4: Repository Link

Jika memungkinkan submit via repository:
```
Path: docs/LAPORAN_RISET.md
Path: docs/EXPERIMENT_LOGS.md
```

---

## 📝 Cara Menulis di Laporan Utama Anda

### Template Intro di BAB Metodologi/Implementasi:

```
Implementasi Google Sign-In dengan Firebase Authentication pada 
platform Web dan Android telah dilakukan dengan pendekatan 
eksperimental. Detail lengkap implementasi, kode, dan hasil 
eksperimen dapat dilihat pada Lampiran A, B, dan C.

Lampiran A berisi laporan riset lengkap yang mencakup landasan 
teori, metodologi, implementasi detail, analisis, dan kesimpulan. 
Lampiran B berisi dokumentasi teknis dengan tabel lampiran, diagram 
flow autentikasi, dan perbandingan metode login. Lampiran C berisi 
log eksperimen real yang menjadi bukti empiris dari penelitian ini.
```

### Template Citation di Laporan:

**Inline citation:**
```
...implementasi mengikuti pola resmi FlutterFire [Lampiran A, 
Bab 5.2] dengan OAuth credential transformation [Lampiran A, 
Bab 7.2]...

...perbandingan metode popup, redirect, dan native dapat dilihat 
pada tabel perbandingan [Lampiran B, Tabel Perbandingan]...

...diagram flow autentikasi Android menunjukkan proses end-to-end 
[Lampiran B, Diagram Flow Android]...

...error ApiException 12500 berhasil diidentifikasi dan resolved 
[Lampiran C, Log #4]...
```

**Di Bibliography/Daftar Pustaka:**
```
[Lampiran A] Alpinnz. (2025). Laporan Riset: Implementasi Firebase 
Google Sign-In pada Flutter untuk Platform Web dan Android. 
Research Documentation. Available: docs/LAPORAN_RISET.md

[Lampiran B] Alpinnz. (2025). Lampiran Teknis: Tabel Lampiran, 
Diagram Flow, dan Perbandingan Metode Login. Research Documentation. 
Available: docs/LAMPIRAN_TEKNIS.md

[Lampiran C] Alpinnz. (2025). Experiment Logs: Dokumentasi Log Real 
dari Eksperimen Google Sign-In. Research Documentation. 
Available: docs/EXPERIMENT_LOGS.md
```

---

## 🎓 Tips untuk Laporan Akademis

### DO ✅
- Reference spesifik ke bab/section (misal: "Lampiran A, Bab 5.2")
- Jelaskan konteks sebelum reference lampiran
- Gunakan lampiran sebagai detail teknis, bukan pengganti penjelasan
- Print dengan formatting yang rapi

### DON'T ❌
- Jangan copy-paste seluruh lampiran ke laporan utama
- Jangan reference lampiran tanpa konteks
- Jangan lupa numbering halaman di lampiran
- Jangan submit tanpa review formatting

---

## 📊 Verifikasi Sebelum Submit

### Checklist Final:

- [ ] LAPORAN_RISET.md ada dan readable
- [ ] EXPERIMENT_LOGS.md ada dan readable  
- [ ] Tidak ada typo atau formatting error
- [ ] Code snippets akurat
- [ ] Link eksternal masih valid
- [ ] Tidak ada informasi sensitif
- [ ] PDF formatting rapi (jika convert ke PDF)
- [ ] Halaman numbering konsisten
- [ ] Sudah di-review sekali lagi

---

## 🎉 Quick Start

**Untuk langsung mulai:**

1. **Baca LAPORAN_RISET.md** untuk memahami isi lengkap
2. **Convert ke PDF** dengan salah satu cara di atas
3. **Beri nama:** 
   - `Lampiran_A_Laporan_Riset_Firebase_Google_SignIn.pdf`
   - `Lampiran_B_Lampiran_Teknis_Firebase_Google_SignIn.pdf`
   - `Lampiran_C_Experiment_Logs_Firebase_Google_SignIn.pdf`
4. **Submit** sebagai lampiran di riset Anda

**Waktu estimasi:** 15-20 menit

---

## 📞 Troubleshooting

### Q: Pandoc tidak terinstall?
**A:** Install via Homebrew (Mac):
```bash
brew install pandoc
brew install --cask basictex  # Untuk PDF support
```

### Q: Formatting error saat convert PDF?
**A:** Gunakan VS Code extension "Markdown PDF" sebagai alternatif

### Q: File terlalu besar?
**A:** Kompres PDF:
```bash
gs -sDEVICE=pdfwrite -dCompatibilityLevel=1.4 \
   -dPDFSETTINGS=/ebook -dNOPAUSE -dQUIET -dBATCH \
   -sOutputFile=output_compressed.pdf input.pdf
```

### Q: Perlu format lain (Word, HTML)?
**A:** Pandoc support multiple format:
```bash
# Word
pandoc LAPORAN_RISET.md -o laporan.docx

# HTML
pandoc LAPORAN_RISET.md -o laporan.html
```

---

## 📂 Lokasi File

**Full path:**
```
/Users/alpinnz/Projects/Personal/research/research_firebase_google/docs/
├── LAPORAN_RISET.md          ← LAMPIRAN A (WAJIB)
├── LAMPIRAN_TEKNIS.md        ← LAMPIRAN B (WAJIB)
├── EXPERIMENT_LOGS.md        ← LAMPIRAN C (WAJIB)
├── RINGKASAN_EKSEKUTIF.md    ← Optional summary
├── INDEX.md                  ← Optional daftar isi
└── CHECKLIST.md              ← Verification checklist
```

---

## ✅ READY TO GO!

Dokumentasi Anda **100% SIAP** untuk dilampirkan ke laporan riset Firebase Google Sign-In untuk platform Android dan Web.

**Rekomendasi cepat:**
1. Convert LAPORAN_RISET.md ke PDF
2. Convert LAMPIRAN_TEKNIS.md ke PDF
3. Convert EXPERIMENT_LOGS.md ke PDF
4. Lampirkan sebagai Appendix A, B, & C
5. Done!

---

**Dibuat:** 2 Desember 2025  
**Versi:** 1.0  
**Status:** Final & Ready for Submission

