---
title: FitZone
seo_title: FitZone – Gym Membership, Renewal and Payment Tracking
seo_description: Abdul Razzaq built FitZone, a live React and Express dashboard for gym staff to track memberships, renewals and payments with MongoDB.
order: 5
category: Gym management
status: Live
description: I built a membership dashboard that brings renewals, payment records and active member counts into one place for gym staff.
intro: FitZone helps gym staff confirm memberships, record payments and track renewals, while administrators can review active memberships and revenue. I built the React dashboard and its Express and MongoDB APIs, including role checks for administrative operations.
stack: React · Node.js · Express · MongoDB · Vercel
software_type: WebApplication
software_credit: creator
repo_url: https://github.com/abdulrazzaq27/gym
demo: https://gym-gamma-dusky.vercel.app/
image: gym-live.webp
width: 1360
height: 850
alt: FitZone Admin homepage introducing membership and revenue tracking
---
## At the front desk

When a member arrives, staff need to know whether their membership is active and when it expires. A payment list alone makes that hard to answer.

I built a workflow around the member record. Staff can track renewal dates alongside subscription payments, and administrators can review active memberships and revenue across the gym.

The project’s public landing page includes an Interactive Demo entry for exploring FitZone.

## Keeping roles separate

I used Express and MongoDB for the membership and payment APIs. Authentication middleware checks the signed-in user and restricts administrative operations by role. The React dashboard presents a different level of detail for day-to-day work and for reporting.
