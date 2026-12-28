---
title: RestroManager
seo_title: RestroManager – Real-Time Restaurant Order Management
seo_description: Abdul Razzaq contributed React staff views, Express APIs and Socket.IO order updates to RestroManager, a live restaurant ordering system.
order: 3
category: Restaurant operations
status: Live
description: I contributed to a shared ordering system that helps waiters, kitchen staff and cashiers follow an order from the table to the bill.
intro: RestroManager gives waiters, kitchen staff and cashiers a shared view of restaurant orders. On this team project, I built role-specific React views, connected them to a shared order model in MongoDB and worked on Express routes and Socket.IO updates.
stack: React · Express · MongoDB · Socket.IO
software_type: WebApplication
software_credit: contributor
repo_url: https://github.com/Osman-bin-nasir/restaurant-management-system
repo_label: Team source
demo: https://resto-sigma-nine.vercel.app/
demo_label: Demo sign-in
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
