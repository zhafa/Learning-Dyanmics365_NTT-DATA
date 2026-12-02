# Design Note - Level 1

Catatan ini menjelaskan alasan di balik kode Level 1 (soft allocation di Sales Line). Tidak ada satu pun objek base app yang diubah.

## 1. Kenapa memilih event ini

Peringatan stok harus muncul tepat setelah user selesai mengisi quantity, dan base app tidak boleh disentuh. Event subscriber pada field Quantity di Sales Line cocok untuk itu: logika standar BC jalan duluan, baru kode saya ikut bereaksi.

Awalnya subscriber hanya mendengarkan Quantity. Waktu dites, ketahuan ada celah. Kalau user mengisi quantity di lokasi yang stoknya cukup, lalu pindah ke lokasi yang stoknya kosong, peringatan tidak muncul. Penyebabnya sederhana: pengecekan hanya terpanggil saat Quantity berubah.

Karena itu sekarang ada tiga event yang memicu pengecekan yang sama: Quantity, Location Code, dan Variant Code. Ketiganya memanggil satu procedure bersama, jadi aturan stok cukup ditulis di satu tempat.

Subscriber hanya memproses baris yang memang relevan:
- bukan record sementara
- Type-nya Item dan nomor item sudah terisi
- Document Type-nya Order (Quote dan Invoice dilewati)

## 2. OnBeforeValidate vs OnAfterValidate

| | OnBeforeValidate | OnAfterValidate |
|---|---|---|
| Kapan jalan | Sebelum validasi standar field | Setelah validasi standar selesai |
| Quantity (Base) | Masih nilai lama | Sudah dihitung dari quantity baru (masih perlu dibuktikan dengan breakpoint) |
| Input sudah lolos aturan standar | Belum, input masih bisa ditolak setelahnya | Sudah |
| Pilihan saya | Tidak | **Ya** |

Saya memilih OnAfterValidate karena tiga alasan:
1. Peringatan membandingkan Quantity (Base) dengan stok, jadi nilai itu harus sudah dihitung dari quantity yang baru.
2. Kalau BC menolak inputnya, peringatan saya memang tidak perlu muncul.
3. Kode saya hanya menambah informasi setelah proses standar selesai, tanpa mengganggunya.

OnBeforeValidate baru cocok kalau saya perlu menghentikan atau menyiapkan sesuatu sebelum logika standar berjalan.

## 3. Risiko kalau Microsoft mengubah validasi Quantity

| Risiko | Cara menanganinya |
|---|---|
| Urutan hitungan di dalam validasi Quantity berubah, sehingga Quantity (Base) belum siap saat event saya jalan | Tes ulang peringatan stok setiap kali ada upgrade BC, terutama pada baris dengan satuan selain satuan dasar |
| Kode lain, seperti konversi atau copy dokumen, ikut memanggil validasi Quantity, jadi pop-up bisa muncul di alur yang tidak diduga | Pengecekan dibuat hanya membaca data dan memakai Message, bukan Error, jadi tidak akan merusak alur. Alur konversi akan ditinjau di Level 2 |
| Message yang muncul dari proses di latar belakang tidak dilihat siapa pun | Pengecekan tidak mengubah data apa pun, jadi tidak ada yang hilang. Kalau butuh aturan yang memblokir, tempatnya di proses release |
| Microsoft mengganti nama atau menghapus field yang dipakai | Compiler langsung memberi tahu setelah upgrade, karena subscriber menyebut field-nya dengan nama |

## 4. Keputusan lain

- **Message, bukan Error.** Peringatan tidak boleh menghentikan proses, misalnya karena stok bisa datang menyusul. Kalau suatu saat butuh aturan yang memblokir, tempatnya di proses release.
- **Cara menghitung stok.** Inventory difilter sesuai Location Code dan Variant Code pada baris, lalu dibandingkan dengan Quantity (Base) supaya satuan ukur ikut diperhitungkan. Item yang bukan bertipe Inventory dilewati.
- **Soft Allocated dihitung otomatis dan hanya bisa dibaca.** Nilainya true kalau Soft Allocated Qty. lebih dari 0 dan tidak melebihi Quantity. Kalau datanya tidak valid, muncul pesan dan centangnya hilang. Angka yang tidak valid tetap tersimpan, jadi alokasi baru dianggap berlaku kalau kotaknya tercentang.
- **Keterbatasan yang saya ketahui.**
  - Stok baru dihitung dari Inventory saja. Order lain yang masih terbuka, reservasi, dan soft allocation lain belum dikurangkan. Ini direncanakan di Level 5 (Free Stock).
  - Baris tanpa Location Code membaca stok di lokasi kosong. Kalau semua stok ada di gudang bernama, peringatan akan terus muncul.
  - Peringatan hanya muncul saat Quantity, Location Code, atau Variant Code divalidasi.