---
name: "Release Prep"
about: "This template is for a release issue"
title: "Do Release of Cwtch 1.xx"
---

# Pre

- [ ] Update Tor
	- [ ] checkout [buildfiles](https://git.openprivacy.ca/openprivacy/buildfiles/) repo
	- [ ] in the `tor` directory run `update-tor-from-expert-bundles.sh`
	- [ ] MacOS needs to have the universal binary harveted from Tor Browser MacOS's .dmg
	- [ ] Checkin and push
	- [ ] update cwtch-ui files: fetch-tor.sh, fetch-tor-macos.sh, fetch-tor-win.ps1  
- [ ] make sure `LIBCWTCH-GO.version` is pointing to the latest [libcwtch-go on build files](https://build.openprivacy.ca/files/) (Ideally a tagged release too)
- [ ] update [repliqate-scripts](https://git.openprivacy.ca/cwtch.im/repliqate-scripts) with new `cwtch-autobindings-v1.xx.x` scripts
- [ ] Download latest translations from lokalise
	- make sure "Include all platform keys" is checked
- [ ] Ensure that the `version` in `pubspec.yml` is updated to the proposed tagged version and the versioncode after the `+` has also been updated since the last release

# Test

- [ ] Linux
- [ ] Windows
- [ ] Macos
- [ ] Android

# Release 

- [ ] Create [new Release](https://git.openprivacy.ca/cwtch.im/cwtch-ui/releases/new) in tag and name of v1.xx.x 
	- [ ] fill in Changelog
- [ ] [Rerun last merge to main build](https://build.openprivacy.ca/cwtch.im/cwtch-ui) build to create version tagged release on [https://build.openprivacy.ca/files/](https://build.openprivacy.ca/files/)
- [ ] Upload results to [releases](https://git.openprivacy.ca/cwtch.im/cwtch-ui/releases)
- [ ] Upload `.aab` to Play Store and promote next release to prod
- [ ] Windows signing:
	- [ ] Checkout latest code on windows build machine
	- [ ] checkout to tagged branch
	- [ ] confirm flutter version is matching build server version or upgrade
	- [ ] run `fetch-libcwtch-go.ps1` and `fetch-tor-win.ps1`
	- [ ] Plug in key
	- [ ] run `windows\build\clean.ps1`
	- [ ] run `windows\build\build.ps1`
	- [ ] run `windows\build\make-signed-installer.ps1`
	- [ ] upload installer to [Releases](https://git.openprivacy.ca/cwtch.im/cwtch-ui/releases)
- [ ] Update debian apt repo
	- [ ] checkout https://git.openprivacy.ca/cwtch.im/deb.cwtch.im
	- [ ] copy .deb file into `repo/cwtch.im/pool/main`
	- [ ] run `update-apt-repo.sh`
	- [ ] commit and push
- [ ] Update update bot
	- [ ] ssh to openprivacy.ca
	- [ ] `cd /opt/update_bot`
	- [ ] run `fetch-release.sh v1.xx.x`
	- [ ] attach to the tmux session named "cwtch"
	- [ ] find and restart the update_bot	
- [ ] Update cwtch.im website
	- [ ] checkout [docs.cwtch.im](https://git.openprivacy.ca/cwtch.im/docs.cwtch.im)
	- [ ] checkout `staging` branch 
	- [ ] update `src/pages/changelog.md`
	- [ ] update `src/components/DownloadFeature/index.js` links
	- [ ] update `src/pages/download.js` links, names and sha512sums
	- [ ] commit and push
	- [ ] find second party to confirm links and hashes

## Post Release

- [ ] Mastodon: post link to blog
- [ ] Patreon: post link to blog
