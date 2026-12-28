// SPDX-License-Identifier: GPL-2.0
/* /proc/kernelx: identifies a KernelX kernel and reports basic state. */
#include <linux/cpumask.h>
#include <linux/init.h>
#include <linux/mm.h>
#include <linux/proc_fs.h>
#include <linux/seq_file.h>
#include <linux/timekeeping.h>
#include <linux/utsname.h>

static int kernelx_info_show(struct seq_file *m, void *v)
{
	seq_printf(m, "kernel: %s\n", utsname()->release);
	seq_printf(m, "cpus_online: %u\n", num_online_cpus());
	seq_printf(m, "memory_kb: %lu\n", totalram_pages() << (PAGE_SHIFT - 10));
	seq_printf(m, "uptime_s: %llu\n", (unsigned long long)ktime_get_boottime_seconds());
	return 0;
}

static int __init kernelx_info_init(void)
{
	if (!proc_create_single("kernelx", 0444, NULL, kernelx_info_show))
		return -ENOMEM;
	return 0;
}
device_initcall(kernelx_info_init);
