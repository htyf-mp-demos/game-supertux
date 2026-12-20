# 迁移验证记录 / Migration Verification

## 2026-09-16 — v0.8.2

- Added the source `welcome_antarctica.stl` Jumpy using its 600 px/s upward
  launch speed, player-facing behavior, stomp damage, fire/ice interactions and
  kickable frozen state
- Added the source-sized 128×160 secret-area trigger with one-shot discovery,
  fade feedback, success audio/haptics and bilingual notification
- HUD and result summary now report secrets; a two-step platform route makes
  the elevated secret reachable with the normal player jump
- Automated contract/gameplay tests: passed
- Real Jumpy physics regression: floor relaunch and player-facing behavior passed
- Secret-route traversal: passed at `x=3305.2, y=317.6`
- Opening traversal, virtual joystick, projectile physics and main 360-frame
  regressions: passed
- Native 1280×720 Metal render inspection passed for Jumpy, secret marker,
  platform route, two-line HUD and touch-control separation
- Exported iOS PCK 180-frame direct load: passed
- HTYF iOS package: `artifacts/supertux-0.8.2-ios.dgz`
  - SHA-256: `bb3cadf2ef462862053c1391e31c40002f39bb64a448690e6af52144b98d0cfa`
- HTYF Android package: `artifacts/supertux-0.8.2-android.dgz`
  - SHA-256: `e80ebd6baddbb8001585c248ecfb5ae125199475acf7f8ff5b5946d7fabf71da`
- Package check: compiled Jumpy and secret-area scripts plus imported sprites,
  icon and sound are present; tests and `node_modules` remain excluded
- SDK files retain their baseline hashes; tracked source remains at commit
  `7221469f7ec2f74014fb46131405743d4389f4b9`.

Device-host and public-share acceptance remain pending; configured HTTPS URLs
are still placeholders.

## 2026-09-16 — v0.8.1

- Replaced the two directional touch buttons with a dynamic horizontal virtual
  joystick: wide-zone activation, analog strength, 16% deadzone, drag tracking
  outside the base, clear pressed feedback and automatic release
- The first finger owns the stick until release while additional fingers remain
  available to the jump and action buttons; pause, focus loss, scene changes and
  control removal clear movement input
- Added bilingual first-level guidance and updated the help screen
- Static joystick mapping tests and real synthetic multi-touch regression: passed
- Opening traversal regression passed at `x=820.8`; projectile physics regression
  and main project 360-frame run also passed
- Native 1280×720 Metal render inspection passed for joystick placement,
  legibility, HUD separation and opening guidance
- Exported iOS PCK 180-frame direct load: passed
- HTYF iOS package: `artifacts/supertux-0.8.1-ios.dgz`
  - SHA-256: `3d7b2e95a8174b6572116f1fe8cc2faed3949666af008de389e51645c292fd1c`
- HTYF Android package: `artifacts/supertux-0.8.1-android.dgz`
  - SHA-256: `5828013782d036b8e0ff08cbd9cbddd73925b6f13ca6acf3c41876ec5bd635ca`
- Package check: compiled `virtual_joystick.gdc` is present; tests and
  `node_modules` remain excluded
- SDK files retain their baseline hashes; tracked source remains at commit
  `7221469f7ec2f74014fb46131405743d4389f4b9`.

Device-host and public-share acceptance remain pending; configured HTTPS URLs
are still placeholders.

## 2026-09-16 — v0.8.0

- Added source-aligned projectile gravity and floor bounce behavior
- Fireballs disappear at side walls; iceballs reverse direction at side walls
- Broken bricks now create four independent textured fragments with outward
  velocity, gravity, rotation and fade-out
- HUD and results include projectile hit statistics; bilingual help and level
  tutorial explain the new behavior
- Automated contract/gameplay tests: passed
- Opening traversal regression: passed at `x=820.8`, preserving the v0.7.1 fix
- Real physics regression: floor bounce, fire/ice wall behavior and four-fragment
  brick spawning passed
- Main project 360-frame run and exported iOS PCK 180-frame direct load: passed
- HTYF iOS package: `artifacts/supertux-0.8.0-ios.dgz`
  - SHA-256: `bb8d174c1ea9767684dd4a83ae5771cfa08460099ef733a78e6279a967e4718d`
- HTYF Android package: `artifacts/supertux-0.8.0-android.dgz`
  - SHA-256: `04bbfaaad5befcc4d76350bfc7e8d227408b3569f3ab02f2d61628a22cfd4f78`
- Package size: approximately 6.1 MiB per platform
- Payload check: compiled fireball, iceball, brick and brick-fragment scripts
  are present; `node_modules` remains excluded
- SDK files retain their baseline hashes; tracked source remains at commit
  `7221469f7ec2f74014fb46131405743d4389f4b9`.

Device-host and public-share acceptance remain pending; configured HTTPS URLs
are still placeholders.

## 2026-09-16 — v0.7.1

- Fixed the first-level opening where two bonus blocks left only 31 pixels
  before the first raised platform, trapping the 31-pixel-wide player collider
  at `x=509.4` even though jump input was accepted
- Moved the first platform 110 pixels right and centralized the opening layout
  coordinates so the game and traversal test use the same geometry
- Opening traversal regression: passed 3/3 deterministic runs; the simulated
  player reached `x=820.8` and landed on the first platform
- Automated contract/gameplay tests and main project 240-frame run: passed
- Exported iOS PCK 180-frame direct load: passed
- HTYF iOS package: `artifacts/supertux-0.7.1-ios.dgz`
  - SHA-256: `e5a03204431c0e8a94ebef5163054fe05ccf05ceb303626e6ed9a5baa8bb4949`
- HTYF Android package: `artifacts/supertux-0.7.1-android.dgz`
  - SHA-256: `70d3af0a5258827f649e34ecd0527d893ac57e92623c228087ab92f56d241342`
- Package size: approximately 6.1 MiB per platform
- Export filter check: local `node_modules` development dependencies are
  excluded from both platform payloads
- SDK files retain their baseline hashes; tracked source remains at commit
  `7221469f7ec2f74014fb46131405743d4389f4b9`.

Device-host and public-share acceptance remain pending; configured HTTPS URLs
are still placeholders.

## 2026-09-16 — v0.7.0

- Godot: `4.7.2.stable.official.ed1daf0bf`
- Automated contract and gameplay tests: passed, including frozen-enemy kick
  direction, sliding state, thaw cancellation and source-aligned slide speed
- Main project 240-frame run and exported iOS PCK 180-frame direct load: passed
- HTYF iOS package: `artifacts/supertux-0.7.0-ios.dgz`
  - SHA-256: `94fa3ea661ee5b692a2dfa1e3520088e259919f87f6e4a2b59ff32c8cbf39ae9`
- HTYF Android package: `artifacts/supertux-0.7.0-android.dgz`
  - SHA-256: `bd4998f75162af560ce1d119214b6d4ad4e9f78f1188de2e7ed3919577ab0803`
- Package size: approximately 6.1 MiB per platform
- Payload check: retained HTYF SDK plus compiled frozen-enemy sliding,
  defeat-statistics and audio-manager scripts; kick/crash sounds are imported
- SDK files retain their baseline hashes; tracked source remains at commit
  `7221469f7ec2f74014fb46131405743d4389f4b9`.

The CLI again reported that no ADB daemon is connected. Device-host and public
share acceptance remain pending; configured HTTPS URLs are still placeholders.

## 2026-09-16 — v0.6.0

- Godot: `4.7.2.stable.official.ed1daf0bf`
- Automated contract and gameplay tests: passed, including ice power grant,
  damage downgrade, projectile speed, 8-second freeze, and fire thaw behavior
- Main project 240-frame run and exported iOS PCK 180-frame direct load: passed
- HTYF iOS package: `artifacts/supertux-0.6.0-ios.dgz`
  - SHA-256: `f223f5deffc28386ec3feeef287f0ff25f537ddafe4ffc6d0bd02c5e80cc718e`
- HTYF Android package: `artifacts/supertux-0.6.0-android.dgz`
  - SHA-256: `23e0c313079b1681dc560b313307ae9d1de5c2dd73c075f506421937811e027f`
- Package size: approximately 6.1 MiB per platform
- Payload check: retained HTYF SDK plus compiled iceball, player, enemy,
  audio and UI scripts; ice flower, ice projectile, overlay and sound imported
- Source preservation check: tracked source remains at commit
  `7221469f7ec2f74014fb46131405743d4389f4b9`.

The CLI again reported that no ADB daemon is connected. Device-host and public
share acceptance remain pending; configured HTTPS URLs are still placeholders.

## 2026-09-16 — v0.5.0

- Godot: `4.7.2.stable.official.ed1daf0bf`
- Automated contract, gameplay and audio-volume tests: passed
- Main project and exported iOS PCK 180-frame headless runs: passed
- Visual inspection: title and settings screens passed at the project's
  1280×720 viewport; controls remain at least 44 logical pixels high.
- HTYF iOS package: `artifacts/supertux-0.5.0-ios.dgz`
  - SHA-256: `9d1549a1beed7787db7320d1bfe491b01eb633f0cea4e9685cd68e0352bfa9f1`
- HTYF Android package: `artifacts/supertux-0.5.0-android.dgz`
  - SHA-256: `e88786bc09ccb5316164caa61686534e6127548941b8d17366ab0acc4f33543b`
- Package size: approximately 6.1 MiB per platform
- Payload check: retained HTYF SDK, compiled audio manager, looping menu/level
  music, nine sound effects, and updated gameplay/UI scripts are present.
- SDK files retain their baseline hashes; tracked source remains at commit
  `7221469f7ec2f74014fb46131405743d4389f4b9`.

The CLI again reported that no ADB daemon is connected. Device-host and public
share acceptance remain pending; configured HTTPS URLs are still placeholders.

## 2026-09-16 — v0.4.0

- Godot: `4.7.2.stable.official.ed1daf0bf`
- Automated contract, enemy, power-state, projectile and brick tests: passed
- Visual 1280×720 inspection: title, world selection, gameplay HUD, touch
  controls and pause card passed; touch controls render at approximately 96 px.
- Exported iOS PCK 180-frame direct load: passed
- HTYF iOS package: `artifacts/supertux-0.4.0-ios.dgz`
  - SHA-256: `251e48e651460ba120334ff649ffff0502162aa0769db2476d4d827d47bf3b2f`
- HTYF Android package: `artifacts/supertux-0.4.0-android.dgz`
  - SHA-256: `da99aa237bd60042ff59979c36e3f1e12dc8bca672258e5eb27ab46a58229f1b`
- Package size: approximately 3.1 MiB for iOS and 3.2 MiB for Android
- Payload check: retained HTYF SDK plus compiled UI theme, power-up,
  fireball, breakable-brick and player scripts are present.
- Source preservation check: tracked source remains at commit
  `7221469f7ec2f74014fb46131405743d4389f4b9` with manifest SHA-256
  `9d9cd4985efd1f0b3c1a7c25030c087660651f4ab54415de43121ecb2acb8578`.

The CLI again reported that no ADB daemon is connected. Device-host and public
share acceptance remain pending; configured HTTPS URLs are still placeholders.

## 2026-09-16 — v0.3.0

- Godot: `4.7.2.stable.official.ed1daf0bf`
- Automated contract, stomp, ledge and bonus-block tests: passed
- Main project and exported iOS PCK 120-frame headless runs: passed
- HTYF iOS package: `artifacts/supertux-0.3.0-ios.dgz`
  - SHA-256: `d71a1f3eccfcffdb399aff9880cc34dfc8f426207dfd005871fc948456cfa1d3`
- HTYF Android package: `artifacts/supertux-0.3.0-android.dgz`
  - SHA-256: `48c4d02f073e23a6135dc24801117b53b09ab3a7dac3e1d5562538dd45cb6335`
- Package size: approximately 2.8 MiB per platform
- Payload check: HTYF SDK plus the compiled Snowball, Smartball and bonus-block
  scripts are present; development tests and migration records remain excluded.
- Source preservation check: tracked source remains at commit
  `7221469f7ec2f74014fb46131405743d4389f4b9` with manifest SHA-256
  `9d9cd4985efd1f0b3c1a7c25030c087660651f4ab54415de43121ecb2acb8578`.

Physical-device and public-share acceptance remain pending for the same host,
ADB and placeholder-URL reasons recorded below.

## 2026-09-15 — v0.2.0

- Godot: `4.7.2.stable.official.ed1daf0bf`
- Automated contract and Snowball behavior tests: passed
- Main scene 30-frame headless run: passed
- Exported iOS PCK direct 30-frame load: passed
- HTYF iOS package: `artifacts/supertux-0.2.0-ios.dgz`
  - SHA-256: `1f2642744fec79102a925b3f989fd555974d55cb33e8eafd53e4fc79b7953b20`
- HTYF Android package: `artifacts/supertux-0.2.0-android.dgz`
  - SHA-256: `d6bb8e45410573415dbd48a8729be92ec412834e2e530963e5def6a24af2ba66`
- Package size: approximately 2.8 MiB per platform
- Payload check: retained HTYF SDK, main scene, player controller and new
  Snowball bytecode are present; tests, migration documents and previous
  packages are excluded.
- Source preservation check: tracked source remains at commit
  `7221469f7ec2f74014fb46131405743d4389f4b9` with manifest SHA-256
  `9d9cd4985efd1f0b3c1a7c25030c087660651f4ab54415de43121ecb2acb8578`.

Physical-device acceptance remains pending because no Android Debug Bridge
daemon is available and an HTYF iOS host was not connected. Public sharing is
also pending while the two HTTPS settings in `app.json` remain placeholders.

## 2026-09-15 — v0.1.0

- Godot: `4.7.2.stable.official.ed1daf0bf`
- Automated tests: passed
- Main scene headless load: passed
- Exported iOS PCK direct load: passed
- HTYF iOS package: `artifacts/supertux-0.1.0-ios.dgz`
  - SHA-256: `a812d70aef192f9dca3a4ef8e0f821f288fa68156894d17d7a6e9a571353b246`
- HTYF Android package: `artifacts/supertux-0.1.0-android.dgz`
  - SHA-256: `78b7111184d9f8ef294080ccf72e0f33f16ae4d7fa81f2b8d598e313ab8fdb45`
- Package size: approximately 2.8 MiB per platform
- Export filter check: development tests, migration documents, prior packages,
  and `dist/` output are excluded from the game payload.
- SDK check: `HtyfSdk` autoload resolves and the retained SDK files are present
  in the exported payload.

The Godot command line reports that no Android Debug Bridge daemon is running.
This does not fail packaging, but physical-device acceptance remains pending.
Public link and QR acceptance also remain pending because the configured URLs
are placeholders.
# 2026-09-16 — v0.9.0

- Godot: `4.7.2.stable.official.ed1daf0bf`
- Native `VirtualJoystick` API probe: Following mode, deadzone, clamp zone,
  InputMap actions and touch signals verified on the exact target engine.
- Automated tests passed: contract/gameplay, joystick multi-touch and ownership,
  two-level lifecycle/dimensions, opening traversal, Jumpy physics, projectile
  physics, and the original level-one secret route.
- Level 1 imported at 310×30 tiles (9920×960 px); level 2 imported at 380×35
  tiles (12160×1120 px). Both retain source tile IDs, solid layers, object
  coordinates and end-sequence triggers.
- Exported iOS PCK direct load for 240 frames: passed.
- HTYF iOS package: `artifacts/supertux-0.9.0-ios.dgz`
  - SHA-256: `66cfbff5790c2e965bba296fb318753d54450e556124b7b5830d96d708b7c0fd`
- HTYF Android package: `artifacts/supertux-0.9.0-android.dgz`
  - SHA-256: `af31a44aa8c9fb97b62b19eaa38be1da5ed5dfafc86b2f3a0b5f36767889321c`
- SDK hashes remain unchanged; tracked source remains at commit
  `7221469f7ec2f74014fb46131405743d4389f4b9`.

The CLI reports no connected ADB daemon. Device-host acceptance and public
sharing remain pending; the HTTPS URLs are still placeholders.
