KAEVY HUB v5.1 — MODULAR PREPARATION PACKAGE

Isi paket:
- KAEVY_HUB_v5_1_FULL.lua: full source asli, tetap menjadi LocalScript utuh yang menjadi sumber utama.
- File .txt bernomor: bagian kode yang diekstrak menurut fitur untuk memudahkan pencarian/edit.

PENTING:
File .txt bukan ModuleScript mandiri dan tidak bisa dipanggil dengan require() begitu saja.
Kode v5.1 memakai banyak variabel lokal dan referensi silang antarbagian. Memecahnya menjadi
ModuleScript sungguhan membutuhkan refactor dependency dan pengujian di Roblox Studio.
Jangan gunakan potongan .txt sebagai loader.

Target struktur setelah refactor dan pengujian di Roblox Studio:
StarterPlayer
  StarterPlayerScripts
    KAEVYClient (LocalScript)
  [atau ReplicatedStorage]
    KAEVYModules (Folder)
      Config (ModuleScript)
      Loading (ModuleScript)
      Window (ModuleScript)
      Navigation (ModuleScript)
      General (ModuleScript)
      Fly (ModuleScript)
      Themes (ModuleScript)
      Settings (ModuleScript)
      Performance (ModuleScript)

Catatan: file sumber ini belum diuji di Roblox Studio.
