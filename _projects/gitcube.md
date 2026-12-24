---
title: GitCube
order: 4
category: Developer tooling
status: Published
description: I built a GitHub Action and CLI that turn contribution history into a looping 3D cube for a profile README.
stack: JavaScript · Node.js · GitHub Actions
repo: GitCube
demo: https://github.com/marketplace/actions/gitcube-contribution-animation
demo_label: Marketplace
image: gitcube.webp
width: 1360
height: 850
alt: GitCube on GitHub Marketplace with a preview of its rendered three-dimensional cube
---
## An animation that fits a README

A GitHub profile can display an image, but it cannot run a custom interactive renderer. I moved the rendering into a command-line tool that generates a GIF. A scheduled GitHub Action can refresh the file in the profile repository.

## Two time scales

Yearly contributions select one of six cube designs. Recent commits determine how complex the moves are. Separating the two lets a quiet month slow down the animation without changing the design a developer earned over the year.

## Closing the loop

A visible jump between the last and first frames breaks the illusion of continuous movement. I used sequences that return the cube to its starting state when applied twice. That makes the loop work with real moves, including on mirror cubes whose pieces have different shapes.
