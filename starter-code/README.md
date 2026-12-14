# Starter code Pertemuan 13

| Berkas | Untuk |
|---|---|
| `panggil_syscall.c` | E2: printf vs write vs syscall(SYS_getpid). `cc -Wall -Wextra -std=c11 panggil_syscall.c -o panggil_syscall` |
| `modul/hello_trpl.c` + `modul/Makefile` | E4–E6: modul kernel dengan parameter `nama` dan berkas `/proc/trpl_hello`. `make` di folder modul. |

Diuji 3 Nov 2026: panggil_syscall + strace di Ubuntu 24.04; modul dikompilasi tanpa peringatan kode terhadap headers 6.8.0-147-generic dan 7.0.0-42-generic. **insmod/rmmod belum diuji runtime** — dosen menjalankannya di VM sebelum kelas.
