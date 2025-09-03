
# Blueprint: Hero App UI Redesign

## Overview

This document outlines the plan to redesign the home screen of the Hero App to create a more modern, geeky, and user-friendly experience.

## Current State

The current home screen has a simple list view of heroes with basic information and actions. The design is functional but lacks visual appeal and a "geeky" feel.

## Redesign Plan

### 1. Visual Enhancements

*   **Background:** Add a background image related to the hero universe to create a more immersive experience.
*   **Layout:** Replace the `ListView` with a `GridView` to display more heroes in a visually appealing way.
*   **Hero Cards:** Redesign the hero cards with:
    *   A glassmorphism effect using a `ClipRRect` and a `BackdropFilter`.
    *   A gradient border to make the cards pop.
    *   A more dynamic layout for the hero's name, universe, and actions.
*   **Fonts and Colors:** Use custom fonts and a new color scheme to match the geeky theme.

### 2. Code Implementation

*   **`pubspec.yaml`:**
    *   Add the new background image to the `assets` section.
*   **`lib/pages/home_screen.dart`:**
    *   Use a `Stack` to layer the background image and the content.
    *   Use a `GridView.builder` to create the hero grid.
    *   Create a new `_HeroCard` widget to encapsulate the card design.
    *   Use a `BackdropFilter` with a `ImageFilter.blur` to create the glassmorphism effect.
    *   Use a `Container` with a `BoxDecoration` and a `LinearGradient` for the gradient border.

## Actionable Steps

1.  Create `assets/background/background.jpg`.
2.  Update `pubspec.yaml` to include the new asset.
3.  Modify `lib/pages/home_screen.dart` to implement the new design.
4.  Run `flutter pub get` to update dependencies.
5.  Run `flutter format .` to format the code.
6.  Analyze the code for any errors.
