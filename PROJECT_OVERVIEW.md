# Destiny2D Project Overview

## Project

Destiny2D is a personal, non-commercial, 2D side-scrolling game prototype inspired by Destiny combat and universe themes. It is built with Godot 4.x and GDScript.

## Current Development Stage

The repository contains an early side-scroller player implementation and a separate Guardian combat arena prototype. The two implementations have not yet been integrated and no end-to-end playability has been verified in this environment.

## Major Systems

- State-based CharacterBody2D player movement
- Coyote-time and jump-buffer components
- Level loading and scene-transition infrastructure
- Level and tileset resources
- Guardian combat, health, shields, projectiles, grenades, and super-energy prototype scripts
- Enemy health and test-dummy damage handling
- Processed enemy and boss sprite assets for five factions
- Asset-processing utilities for Aseprite and source sheets

## Platforms

- Windows
- macOS

## Long-Term Goals

The project is intended to expand toward Guardian classes, data-driven weapons, enemy factions, bosses, strikes, dungeons, progression, loot, and a level editor. These systems should be added incrementally after the first Guardian combat prototype is working and validated.
