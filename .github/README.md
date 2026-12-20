# Kernel of the One UI port for POCO F5 (marble)

Source of the Linux 6.6 kernel used by an unofficial One UI 9 port for the POCO F5 / Redmi Note 12 Turbo (`marble`).

It is the kernel of [Evolution X](https://github.com/Evolution-X-Devices/kernel_xiaomi_sm8450) at commit
[`566736219164`](https://github.com/Evolution-X-Devices/kernel_xiaomi_sm8450/commit/5667362191649c16eb5c4b5bda9ee792a5851505)
(Linux 6.6.164), built with a different configuration. **No source file of the kernel is changed**: this branch only
adds [`oneui/`](../oneui) and this page.

## Configuration changes

[`oneui/marble.config`](../oneui/marble.config) is the configuration of the Evolution X 12.5 release for marble with
these options turned off:

| Option | Reason |
|---|---|
| `CONFIG_KSU` | KernelSU-Next (root). The port ships without root. |
| `CONFIG_NOMOUNT` | Hides files replaced by root modules. Only useful together with KernelSU. |
| `CONFIG_MODULE_SIG_PROTECT` | Lets only modules signed with the key of the same build export GKI symbols. The prebuilt modules of Evolution X are signed with a key that is not available, so Bluetooth and others would not load. |

`CONFIG_LOCALVERSION` holds the complete release string of the original kernel. The other differences follow from these
options or from the build host.

## Build

```bash
git clone --filter=blob:none -b oneui-marble-6.6 https://github.com/oscar-jung/android_kernel_xiaomi_marble
cd android_kernel_xiaomi_marble
oneui/build.sh        # -> ../out/arch/arm64/boot/Image
```

The compiler is the same as in the original build (Android clang r510928). Two builds differ only in the module signing
key, which the kernel build generates each time.

## Modules and device trees

The port uses the prebuilt modules and device trees of Evolution X unchanged. Their sources:

- Modules in this tree: the same commit as above
- [kernel_xiaomi_sm8450-modules](https://github.com/Evolution-X-Devices/kernel_xiaomi_sm8450-modules), commit `5dd50143fb03`
- [kernel_xiaomi_sm8450-devicetrees](https://github.com/Evolution-X-Devices/kernel_xiaomi_sm8450-devicetrees), branch `cnb-6.6`

## Credits and license

Thanks to Evolution X, cupid-development, LineageOS and the Android Common Kernel project. The kernel is licensed under
the [GNU General Public License v2](../COPYING).
