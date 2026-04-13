// SPDX-License-Identifier: MIT
/*
 * lab_kmod.c
 *
 * A small out-of-tree practice module for QEMU + Yocto labs.
 *
 * It exposes:
 *   - /dev/labkmod        (misc character device)
 *   - /sys/class/misc/labkmod/counter   (rw)
 *   - /sys/class/misc/labkmod/last_cmd  (ro)
 *   - /sys/module/lab_kmod/parameters/* (module parameters)
 */

#include <linux/device.h>
#include <linux/fs.h>
#include <linux/init.h>
#include <linux/kernel.h>
#include <linux/kstrtox.h>
#include <linux/miscdevice.h>
#include <linux/module.h>
#include <linux/mutex.h>
#include <linux/string.h>
#include <linux/sysfs.h>
#include <linux/uaccess.h>

#define LAB_NAME        "labkmod"
#define LAB_BUF_SIZE    128

static DEFINE_MUTEX(lab_lock);

static int counter;
module_param(counter, int, 0644);
MODULE_PARM_DESC(counter, "Initial counter value");

static char greeting[64] = "hello-from-lab";
module_param_string(greeting, greeting, sizeof(greeting), 0644);
MODULE_PARM_DESC(greeting, "Greeting string shown by the driver");

static char last_cmd[LAB_BUF_SIZE] = "boot";


static void lab_update_last_cmd(const char *cmd)
{
	strscpy(last_cmd, cmd, sizeof(last_cmd));
	strim(last_cmd);
}

static ssize_t counter_show(struct device *dev,
			    struct device_attribute *attr,
			    char *buf)
{
	int value;

	mutex_lock(&lab_lock);
	value = counter;
	mutex_unlock(&lab_lock);

	return sysfs_emit(buf, "%d\n", value);
}

static ssize_t counter_store(struct device *dev,
			     struct device_attribute *attr,
			     const char *buf,
			     size_t count)
{
	int value;
	int ret;

	ret = kstrtoint(buf, 10, &value);
	if (ret)
		return ret;

	mutex_lock(&lab_lock);
	counter = value;
	lab_update_last_cmd("sysfs:set-counter");
	mutex_unlock(&lab_lock);

	pr_info("%s: counter set via sysfs -> %d\n", LAB_NAME, value);
	return count;
}

static ssize_t last_cmd_show(struct device *dev,
			     struct device_attribute *attr,
			     char *buf)
{
	char snapshot[LAB_BUF_SIZE];

	mutex_lock(&lab_lock);
	strscpy(snapshot, last_cmd, sizeof(snapshot));
	mutex_unlock(&lab_lock);

	return sysfs_emit(buf, "%s\n", snapshot);
}

static DEVICE_ATTR_RW(counter);
static DEVICE_ATTR_RO(last_cmd);

static struct attribute *lab_attrs[] = {
	&dev_attr_counter.attr,
	&dev_attr_last_cmd.attr,
	NULL,
};

static const struct attribute_group lab_attr_group = {
	.attrs = lab_attrs,
};

static ssize_t lab_read(struct file *file, char __user *buf,
			size_t count, loff_t *ppos)
{
	char kbuf[LAB_BUF_SIZE];
	char cmd_snapshot[LAB_BUF_SIZE];
	int value;
	size_t len;

	mutex_lock(&lab_lock);
	value = counter;
	strscpy(cmd_snapshot, last_cmd, sizeof(cmd_snapshot));
	len = scnprintf(kbuf, sizeof(kbuf),
			"counter=%d last_cmd=%s greeting=%s\n",
			value, cmd_snapshot, greeting);
	mutex_unlock(&lab_lock);

	return simple_read_from_buffer(buf, count, ppos, kbuf, len);
}

static ssize_t lab_write(struct file *file, const char __user *buf,
			 size_t count, loff_t *ppos)
{
	char kbuf[LAB_BUF_SIZE];
	size_t len;
	int value;
	int ret;

	len = min(count, (size_t)(LAB_BUF_SIZE - 1));
	if (copy_from_user(kbuf, buf, len))
		return -EFAULT;

	kbuf[len] = '\0';
	strim(kbuf);

	mutex_lock(&lab_lock);
	lab_update_last_cmd(kbuf);

	if (sysfs_streq(kbuf, "inc")) {
		counter++;
	} else if (sysfs_streq(kbuf, "reset")) {
		counter = 0;
	} else if (!strncmp(kbuf, "inc ", 4)) {
		ret = kstrtoint(kbuf + 4, 10, &value);
		if (!ret)
			counter += value;
	} else if (!strncmp(kbuf, "set ", 4)) {
		ret = kstrtoint(kbuf + 4, 10, &value);
		if (!ret)
			counter = value;
	}

	pr_info("%s: write '%s' -> counter=%d\n", LAB_NAME, kbuf, counter);
	mutex_unlock(&lab_lock);

	return count;
}

static const struct file_operations lab_fops = {
	.owner = THIS_MODULE,
	.read = lab_read,
	.write = lab_write,
	.llseek = no_llseek,
};

static struct miscdevice lab_miscdev = {
	.minor = MISC_DYNAMIC_MINOR,
	.name = LAB_NAME,
	.fops = &lab_fops,
	.mode = 0666,
};

static int __init lab_init(void)
{
	int ret;

	ret = misc_register(&lab_miscdev);
	if (ret) {
		pr_err("%s: failed to register misc device: %d\n", LAB_NAME, ret);
		return ret;
	}

	ret = sysfs_create_group(&lab_miscdev.this_device->kobj, &lab_attr_group);
	if (ret) {
		pr_err("%s: failed to create sysfs group: %d\n", LAB_NAME, ret);
		misc_deregister(&lab_miscdev);
		return ret;
	}

	pr_info("%s: loaded (counter=%d, greeting=%s)\n",
		LAB_NAME, counter, greeting);
	return 0;
}

static void __exit lab_exit(void)
{
	sysfs_remove_group(&lab_miscdev.this_device->kobj, &lab_attr_group);
	misc_deregister(&lab_miscdev);
	pr_info("%s: unloaded\n", LAB_NAME);
}

module_init(lab_init);
module_exit(lab_exit);

MODULE_AUTHOR("OpenAI / FPT lab scaffold");
MODULE_DESCRIPTION("Practice out-of-tree kernel module for Yocto/QEMU labs");
MODULE_LICENSE("MIT");
