---
title: RestroManager
order: 3
category: Restaurant operations
status: Live
description: I built a shared ordering system so waiters, kitchen staff and cashiers can follow the same order from the table to the bill.
stack: React · Express · MongoDB · Socket.IO
repo: restaurant-management-system
demo: https://resto-sigma-nine.vercel.app/auth/login
image: restro.webp
width: 1180
height: 582
alt: RestroManager sign-in screen describing access for different restaurant roles
---
## One order, several views

A waiter needs to know when a dish is ready. The kitchen needs incoming tickets, while the cashier needs the current bill. A single dashboard showing everything would make each job harder.

I built separate React views for these roles and connected them to a shared order model in MongoDB. An order links the menu selection to a table so staff can follow it through service.

## Separating updates from notifications

I used Express routes with validation and middleware to handle changes to orders. Socket.IO carries live updates between the kitchen and front of house so a waiter can see a status change without refreshing the page.

## Enforcing permissions

I implemented JWT authentication and role checks in the API. The interface also uses the role to show the relevant actions, so a kitchen worker can focus on tickets while managers review sales and expenses.
