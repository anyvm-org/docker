# Run AnyVM on balena

This is a community proof of concept from BlackOut Secure, not an official
AnyVM release or balena support commitment. The
[adapter source](https://github.com/blackoutsecure/anyvm-balena-poc) and the
[existing App listing](https://hub.balena.io/apps/2435655/anyvm-balena-poc)
are separate from `ghcr.io/anyvm-org/anyvm`. The tested adapter pins
AnyVM v0.7.9 and its own QEMU/EDK2 packages; the results below aren't
qualification of the AnyVM Docker image or of AnyVM v0.8.0.

The idea is to keep the Docker experience: `docker run --rm -it ghcr.io/anyvm-org/anyvm --os freebsd`
becomes `ANYVM_OS=freebsd` on a balena service. The adapter builds a
runtime for the fleet's architecture, downloads and verifies the selected
stock image at first boot, and keeps the guest disk in a named `/data` volume.
There is no per-OS container build or custom guest image to prepare.

![AnyVM adapter architecture: balena builds the service; AnyVM selects the guest and QEMU runs it](https://raw.githubusercontent.com/blackoutsecure/anyvm-balena-poc/4f0d3f22642da1d7259ce898572f3a2774ee3269/assets/anyvm-balena-architecture.svg)

## Try the preview on your own device

1. Sign up or sign in at the [balenaCloud Dashboard](https://dashboard.balena-cloud.com/).
   Use your own organization or one where you can create test fleets.
2. Open [Deploy with balena (ARM64)](https://dashboard.balena-cloud.com/deploy?repoUrl=https%3A%2F%2Fgithub.com%2Fblackoutsecure%2Fanyvm-balena-poc&defaultDeviceType=generic-aarch64)
   or [Deploy with balena (x64)](https://dashboard.balena-cloud.com/deploy?repoUrl=https%3A%2F%2Fgithub.com%2Fblackoutsecure%2Fanyvm-balena-poc&defaultDeviceType=generic-amd64).
   Select your organization, a new test fleet name, and the exact device
   type, then select **Create and deploy**. These links request a balenaCloud
   source build; they don't start a GitHub Actions runner. See balena's
   [Deploy button walkthrough with screenshots](https://docs.balena.io/learn/deploy/deploy-with-balena-button).
3. Use **Add device** in the new fleet, download its matching balenaOS
   image, and flash a spare test device using the
   [guide for your hardware](https://docs.balena.io/learn/getting-started).
   Wait for it to come online. Verify usable `/dev/kvm`, sufficient storage,
   and enough RAM for the guest (1 GiB by default) and host. The
   [hardware table](https://github.com/blackoutsecure/anyvm-balena-poc#host-architectures-and-selectable-devices)
   describes architecture compatibility, not KVM certification for every board.
4. Open **Service Variables** for `anyvm`. Set `ANYVM_OS=debian`, then
   set `ANYVM_ENABLE_EXPERIMENTAL=1` last. Leave the image URL, release, and
   architecture overrides unset. The preview is disabled by default.
5. Watch the `anyvm` service logs for the download and the Debian serial
   login banner. A healthy container alone only means QEMU is running. Set
   `ANYVM_VNC=1` if you want to test the
   [private display console](https://github.com/blackoutsecure/anyvm-balena-poc#display-and-gpu).
   It uses an owner-only Unix socket, not a public port. Keep stock guests
   isolated; they retain their upstream credentials.
6. To try FreeBSD, use a **new guest volume or separate test fleet** and set
   `ANYVM_OS=freebsd`. The adapter won't silently reuse a different guest's
   disk. Check the [guest coverage](https://github.com/blackoutsecure/anyvm-balena-poc#supported-guests)
   for other selectors and exceptions.

**CLI alternative:** To test without the Deploy button, clone the adapter,
create a private test fleet for your device in balenaCloud, then run
`balena login --web` and `balena push YOUR_ORG/YOUR_TEST_FLEET --source .`
from the adapter checkout. This creates a deployable release rather than a draft.
Attach only a spare device and follow steps 4–6.

## Publish an App under your own balenaHub account

The App is a standalone deployment (`sw.application`). A Block
(`sw.block`) is for composing an existing fleet. One repository can provide
source for both, but each listing needs its own balena target and a build
context with one root `balena.yml`.

1. Fork the **adapter repository** into your GitHub organization, or publish a
   separately reviewed copy there. Keep the source public so balenaHub users can
   deploy it. The AnyVM Docker repository is not the App's build source.
2. In your adapter source, update the root `balena.yml` name, description,
   version, `assets.repository.data.url`, `assets.logo.data.url`, and
   links in `post-provisioning` to match your copy. Keep `type: sw.application`, the ARM64 default if
   appropriate, and the explicit enable switch. Point both README Deploy
   links at your own public repository. Regenerate the listing manifests and
   validate the source:

   ```sh
   ruby scripts/marketplace-manifests.rb --write
   make test-core
   ```

3. In balenaCloud, choose your organization. If **Apps** is missing from the
   sidebar, enable **Preferences → Experimental Options → Display Apps**.
   Go to **Apps → Create App**, name it, select a supported device type,
   and create it. It starts private. See the
   [official App creation and visibility walkthrough](https://docs.balena.io/learn/develop/apps#publishing-an-app-on-balenahub)
   for Dashboard screenshots.
4. Install the [balena CLI](https://docs.balena.io/reference/balena-cli/),
   then build a draft from the root of your adapter checkout:

   ```sh
   balena login --web
   balena push YOUR_ORG/YOUR_APP --source . --draft
   balena release list YOUR_ORG/YOUR_APP
   ```

5. Review the build in **Releases**. Test the same source with a spare device
   in a private fleet before publishing. Finalize only the draft release you
   reviewed (`balena release finalize RELEASE_ID`, or use **Releases** in
   the Dashboard). Finalizing can roll out to devices that track that target,
   so keep the publishing target private during qualification.
6. In the App's **Settings**, set **Repository URL** to your public adapter
   repository, then turn **App visibility** on. Open your listing in
   [balenaHub](https://hub.balena.io/) and verify its publisher, logo, and
   repository URL. Test **Deploy** into a second empty fleet under an
   authorized account. The Hub button builds from the linked source; the
   release displayed on the listing does not pin the source used by new fleets.
   Use a self-contained source tree: the one-click builder doesn't support
   Git submodules.

### Optional: publish a separate reusable Block

Create a Block under your own organization using balena's
[Block publishing guide](https://docs.balena.io/learn/develop/blocks).
From your adapter checkout, export a separate ARM64 context and push it as a
draft. Replace `YOUR_ORG`, the repo name if different, and the Block slug:

```sh
ruby scripts/package-marketplace.rb --kind block --arch arm64 \
  --repository https://github.com/YOUR_ORG/anyvm-balena-poc \
  --ref main --output .work/your-arm64-block
balena push YOUR_ORG/YOUR_BLOCK --source .work/your-arm64-block --draft
```

Review and finalize that release, set its repository URL and visibility in
the Block settings, then use its release-pinned `image:` reference from another
fleet. Retain the Compose device, volume, network, and lifecycle settings
from the adapter service. Build `--arch amd64` to a separate x64 target if
needed. The [existing public preview Block](https://hub.balena.io/blocks/2438269/anyvm-poc)
is ARM64 only.

GitHub Actions is optional: the adapter's
[listing workflow](https://github.com/blackoutsecure/anyvm-balena-poc/blob/main/.github/workflows/balena-listings.yml)
can stage both contexts and push drafts to existing targets using your own
scoped `BALENA_API_TOKEN` GitHub Actions secret. Enter it in GitHub settings,
not in source. In **Actions → Stage and publish balena listings → Run workflow**,
select the architecture, enable `publish`, and enter your App and/or Block
slugs. The workflow does not create resources, finalize releases, or
make them public; a GHCR tag does not create a Hub listing.

## What I verified

| Test | Result |
| --- | --- |
| App source in balenaCloud | Public source built as drafts for both architectures; a fresh, empty Generic ARM64 fleet activated a first release via CLI. |
| Physical Debian 13/KVM | App and Block reached the serial login screen on dedicated x64 and ARM64 devices. The ARM64 Block used the public image; x64 used a locally built image. |
| Physical FreeBSD 15.1/KVM | x64 reached the serial login screen and reused its disk through service restart, host reboot, and draft update/rollback. The service needed a manual start after host reboot with `restart: "no"`. |
| ARM64 public Block / FreeBSD | Stock FreeBSD reached the serial console and shut down cleanly in a separate local TCG test, not on physical ARM64 KVM. |

Serial banners from the two physical Debian Block runs (log prefixes removed):

```text
ARM64: Debian GNU/Linux 13 localhost ttyAMA0
x64:   Debian GNU/Linux 13 localhost ttyS0
```

![Cropped FreeBSD startup framebuffer from the published ARM64 Block, showing VirtIO initialization in a local TCG run](arm64-freebsd-boot.png)

The same setup reaching a root shell on the guest display:

![FreeBSD 15.1 ARM64 login banner and root shell prompt on the guest framebuffer](arm64-freebsd-login.png)

Both screenshots are from the public ARM64 Block running locally with QEMU
software emulation; they aren't Dashboard or physical-device screenshots.
Both physical test devices were restored to their original release and pin.
The experimental Pi 3 run used a 512 MiB guest with an undervoltage warning;
the 256 MiB trial failed. Use stable power and more headroom for your demo.
The Dashboard button click, workstation-to-device VNC, and a public x64
Block pull are not verified. The automated draft upload was blocked by
token authentication. Haiku did not reach a usable desktop in local x64 testing.
The [guest acceptance CI](https://github.com/blackoutsecure/anyvm-balena-poc/actions/runs/52243521779)
passed on both architectures under TCG.
