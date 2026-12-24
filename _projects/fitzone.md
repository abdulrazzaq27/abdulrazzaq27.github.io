---
title: FitZone
order: 5
category: Gym management
status: Live
description: I built a membership dashboard that brings renewals, payment records and active member counts into one place for gym staff.
stack: React · Node.js · Express · MongoDB · Vercel
repo: gym
demo: https://gym-gamma-dusky.vercel.app/
image: gym-live.webp
width: 1360
height: 850
alt: FitZone Admin homepage introducing membership and revenue tracking
---
## At the front desk

When a member arrives, staff need to know whether their membership is active and when it expires. A payment list alone makes that hard to answer.

I built a workflow around the member record. Staff can track renewal dates alongside subscription payments, and administrators can review active memberships and revenue across the gym.

## Keeping roles separate

I used Express and MongoDB for the membership and payment APIs. Authentication middleware checks the signed-in user and restricts administrative operations by role. The React dashboard presents a different level of detail for day-to-day work and for reporting.
