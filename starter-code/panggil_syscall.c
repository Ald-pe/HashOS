/* panggil_syscall.c — Pertemuan 13: melihat batas user space -> kernel space.
 * Program memakai tiga cara meminta layanan kernel:
 *   1) fungsi pustaka C (printf -> akhirnya write)
 *   2) pembungkus system call (write, getpid)
 *   3) syscall() langsung dengan nomor system call
 * Amati dengan: strace ./panggil_syscall      dan      strace -c ./panggil_syscall
 * Kompilasi : cc -Wall -Wextra -std=c11 panggil_syscall.c -o panggil_syscall */
#define _GNU_SOURCE
#include <stdio.h>
#include <string.h>
#include <sys/syscall.h>
#include <unistd.h>

int main(void) {
    printf("1) lewat printf (pustaka C)\n");
    fflush(stdout);

    const char *pesan = "2) lewat write() langsung\n";
    write(STDOUT_FILENO, pesan, strlen(pesan));

    long pid_a = getpid();                   /* pembungkus */
    long pid_b = syscall(SYS_getpid);        /* nomor system call langsung */
    printf("3) getpid()=%ld, syscall(SYS_getpid)=%ld, nomor SYS_getpid=%d\n", pid_a, pid_b, SYS_getpid);
    return 0;
}
