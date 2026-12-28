---
title: GitCube
seo_title: GitCube – 3D GitHub Contribution Animation
seo_description: Abdul Razzaq built GitCube, a Node.js CLI and GitHub Marketplace Action that renders contribution history as a looping 3D GIF for profile READMEs.
order: 4
category: Developer tooling
status: Published
description: I built a GitHub Action and CLI that turn contribution history into a looping 3D cube for a profile README.
intro: GitCube turns GitHub contribution activity into a looping 3D GIF for a profile README. I built the Node.js CLI and published the GitHub Action so developers can generate a cube locally or refresh it on a schedule.
stack: JavaScript · Node.js · GitHub Actions
software_type: SoftwareSourceCode
software_credit: creator
repo_url: https://github.com/abdulrazzaq27/GitCube
demo: https://github.com/marketplace/actions/gitcube-contribution-animation
demo_label: Marketplace
image: gitcube.webp
width: 1360
height: 850
alt: GitCube on GitHub Marketplace with a preview of its rendered three-dimensional cube
---
## An animation that fits a README

A GitHub profile can display an image, but it cannot run a custom interactive renderer. I moved the rendering into a command-line tool that generates a GIF. A scheduled GitHub Action can refresh the file in the profile repository.

The [GitCube setup guide](https://github.com/abdulrazzaq27/GitCube#put-your-own-cube-on-your-profile) shows how to add the workflow and embed the rendered GIFs in a profile README.

## Two time scales

Yearly contributions select one of six cube designs. Recent commits determine how complex the moves are. Separating the two lets a quiet month slow down the animation without changing the design a developer earned over the year.

## Closing the loop

A visible jump between the last and first frames breaks the illusion of continuous movement. I used sequences that return the cube to its starting state when applied twice. That makes the loop work with real moves, including on mirror cubes whose pieces have different shapes.
