# OpenMSH Platform – Full Development Guide

## Overview
OpenMSH is a decentralized, Godot-based UGC (User Generated Content) platform combining:
- Multiplayer game experiences
- Custom avatars and animation systems
- Community-hosted servers
- Open ecosystem distribution

This guide walks through building the full platform from a nearly empty Godot project.

---

# 1. Project Structure

Create the following structure:

```
/platform
  /core
  /runtime
  /launcher
  /networking
  /avatar
  /sdk
  /cache
```

---

# 2. Core Systems

## 2.1 Platform Singleton

Create an autoload:

```
Platform.gd
```

Responsibilities:
- Device APIs
- Player session
- Global config

---

## 2.2 Device API

```
PlatformDevice.gd
```

Functions:
- get_local_time()
- get_battery()
- get_device_type()

---

# 3. Runtime Loader

## 3.1 Experience Manager

```
ExperienceManager.gd
```

Responsibilities:
- Load PCK files
- Mount resources
- Start/stop experiences

Example:

```gdscript
func load_experience(path, scene):
    ProjectSettings.load_resource_pack(path)
    var s = load(scene).instantiate()
    $ExperienceRoot.add_child(s)
```

---

## 3.2 Experience Structure

```
experience/
  experience.pck
  experience.json
```

Example JSON:

```json
{
  "name": "Example",
  "entry_scene": "res://main.tscn"
}
```

---

# 4. Networking

## 4.1 Client

Use ENet:

```gdscript
var peer = ENetMultiplayerPeer.new()
peer.create_client(ip, port)
multiplayer.multiplayer_peer = peer
```

---

## 4.2 Server

Headless build:

```
godot --headless --main-pack experience.pck
```

---

# 5. Avatar System

## 5.1 Base Avatar Scene

Use your GLB model.

Add:
- AnimationTree
- Skeleton
- BlendSpace

## 5.2 Animation Mapping

Standardize:

```
idle
walk
run
jump
```

---

# 6. Input System

Abstract inputs:

```
move
jump
interact
```

Map to:
- keyboard
- touch
- controller

---

# 7. Graphics Scaling

## Profiles

```
low
medium
high
```

Adjust:
- shadows
- LOD
- textures

---

# 8. Launcher

## Features
- Experience browser
- Server browser
- Profile UI

## Flow

```
Select Experience → Load Runtime → Join Server
```

---

# 9. Server System

## Startup

```
./server --experience path
```

## Features
- Load experience
- Handle players
- Sync state

---

# 10. SDK (Creator Tools)

Create plugin:

```
addons/openmsh_sdk
```

Features:
- Export PCK
- Generate experience.json
- Upload to repo

---

# 11. Asset Loading

## Cache

Store downloads:

```
/user/cache/
```

Check before downloading.

---

# 12. Security

Restrict:
- OS access
- File system
- external HTTP

Allow only via Platform API.

---

# 13. Development Order

1. Runtime loader
2. Avatar system
3. Networking
4. Launcher
5. SDK
6. Server runtime

---

# 14. Next Steps

- Add asset streaming
- Add matchmaking (optional)
- Add marketplace later

---

# End

This document defines the foundation of OpenMSH.
Build iteratively and test each layer before moving forward.

