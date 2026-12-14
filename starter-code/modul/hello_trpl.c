// SPDX-License-Identifier: GPL-2.0
/* hello_trpl.c — Pertemuan 13: modul kernel paling sederhana yang AMAN untuk VM latihan.
 * - Saat dimuat (insmod)  : menulis pesan ke log kernel (lihat dengan: sudo dmesg | tail)
 * - Selama dimuat         : menyediakan berkas baca-saja /proc/trpl_hello
 * - Saat dilepas (rmmod)  : menghapus /proc/trpl_hello dan menulis pesan pamit
 * Parameter: nama (teks), contoh: sudo insmod hello_trpl.ko nama=Kelompok3
 * JANGAN dimuat di komputer host. Hanya di VM latihan yang punya snapshot. */
#include <linux/init.h>
#include <linux/jiffies.h>
#include <linux/module.h>
#include <linux/moduleparam.h>
#include <linux/proc_fs.h>
#include <linux/seq_file.h>

static char *nama = "TRPL";
module_param(nama, charp, 0444);                 /* terlihat di /sys/module/hello_trpl/parameters/nama */
MODULE_PARM_DESC(nama, "Nama yang disapa modul");

static unsigned long jiffies_saat_muat;
static struct proc_dir_entry *entri;

/* dipanggil setiap kali user space membaca /proc/trpl_hello */
static int tampilkan(struct seq_file *m, void *v)
{
	seq_printf(m, "halo %s dari kernel\n", nama);
	seq_printf(m, "modul aktif selama %u ms\n", jiffies_to_msecs(jiffies - jiffies_saat_muat));
	return 0;
}

static int buka(struct inode *inode, struct file *file)
{
	return single_open(file, tampilkan, NULL);
}

static const struct proc_ops ops = {
	.proc_open    = buka,
	.proc_read    = seq_read,
	.proc_lseek   = seq_lseek,
	.proc_release = single_release,
};

static int __init hello_init(void)
{
	jiffies_saat_muat = jiffies;
	entri = proc_create("trpl_hello", 0444, NULL, &ops);
	if (!entri) {
		pr_err("hello_trpl: gagal membuat /proc/trpl_hello\n");
		return -ENOMEM;                         /* insmod gagal dengan pesan jelas */
	}
	pr_info("hello_trpl: dimuat, halo %s\n", nama);
	return 0;
}

static void __exit hello_exit(void)
{
	proc_remove(entri);
	pr_info("hello_trpl: dilepas, sampai jumpa %s\n", nama);
}

module_init(hello_init);
module_exit(hello_exit);

MODULE_LICENSE("GPL");
MODULE_AUTHOR("Praktikum Sistem Operasi TRPL Poliwangi");
MODULE_DESCRIPTION("Modul latihan Pertemuan 13: siklus hidup modul dan /proc");
