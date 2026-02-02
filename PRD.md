# PRD: Kibbly — Family Task Gamification App

**Version:** 1.0 Draft  
**Author:** Guy Elisha / Nix  
**Date:** 2026-01-30  
**Status:** Draft

---

## 1. Overview

### 1.1 Vision
A mobile app that turns household chores into a family game. Parents set up tasks, kids (and all family members) pick them up, complete them, and earn points — leveling up, unlocking rewards, and competing on a family leaderboard.

### 1.2 Problem Statement
- Getting kids to participate in household chores is a daily struggle
- There's no fun incentive structure for routine tasks
- Parents nag, kids resist — everyone loses
- No easy way to track who did what and reward fairly

### 1.3 Target Users
- **Primary:** Families with kids aged 6-16
- **Secondary:** Roommates, shared households
- **Personas:**
  - **Parent (Admin):** Creates family, manages tasks, sets rewards
  - **Kid (Member):** Picks tasks, completes them, earns points
  - **Teen (Member+):** Can also create tasks, suggest rewards

### 1.4 Key Metrics
- Daily Active Users (DAU)
- Tasks completed per family per week
- Family retention at 30/60/90 days
- Avg. session duration
- % of tasks self-assigned vs parent-assigned

---

## 2. Core Concepts

### 2.1 Family
- A **Family** is the top-level group
- Created by one user (becomes **Admin**)
- Other members join via **phone-based invite** (SMS/WhatsApp deep link)
- Each member has a role: **Admin** | **Member** | **Junior** (limited permissions)

### 2.2 Tasks
Tasks are the core unit of the app.

| Property | Description |
|----------|-------------|
| **Title** | e.g., "Take out the trash" |
| **Description** | Optional details / instructions |
| **Category** | Kitchen, Bathroom, Yard, Bedroom, Laundry, Pets, General |
| **Difficulty** | Easy (⭐) / Medium (⭐⭐) / Hard (⭐⭐⭐) / Epic (⭐⭐⭐⭐) |
| **Points** | Auto-calculated from difficulty (configurable) |
| **Schedule** | One-time / Daily / Weekly / Custom (specific days) |
| **Time Slot** | Morning 🌅 / Afternoon ☀️ / Evening 🌙 / Anytime |
| **Assignee** | Specific member / Unassigned (open for anyone) / Rotating |
| **Proof** | Optional: photo or short video proof required for completion |
| **Age Range** | Min age to see/claim this task |
| **Deadline** | Optional: must complete by X time |

### 2.3 Points System

#### Base Points by Difficulty
| Difficulty | Points | Examples |
|-----------|--------|----------|
| Easy ⭐ | 10 pts | Make your bed, put dishes in sink |
| Medium ⭐⭐ | 25 pts | Vacuum a room, load dishwasher |
| Hard ⭐⭐⭐ | 50 pts | Mow the lawn, clean bathroom |
| Epic ⭐⭐⭐⭐ | 100 pts | Deep clean garage, organize pantry |

#### Tipping 🎁
- Any member can **tip** another member from their wallet balance
- Tip amount is deducted from sender's wallet and added to receiver's wallet
- Minimum tip: 1 point
- Notification sent to receiver: "🎁 [Name] tipped you X points!"
- Tip history visible in profile
- Encourages teamwork and appreciation between family members

#### Bonus Points
- **First Task of the Day** 🌟 — +1 bonus point for completing your first task each day
- **5-Day Streak** 🔥 — +10 bonus points when you complete at least 1 task for 5 consecutive days
- **Early Bird** 🐦 — Complete morning task before 8 AM → 1.5x
- **Streak** 🔥 — Complete same daily task 3+ days in a row → 1.2x per streak day (caps at 2x)
- **Speed Bonus** ⚡ — Complete within 50% of expected time → 1.3x
- **Helper Bonus** 🤝 — Help another member with their task → +10 bonus pts
- **Weekend Warrior** 💪 — Complete 5+ tasks on Saturday → 1.5x for all

### 2.4 Weekly Goal
- System calculates total available points from all daily + weekly tasks
- Each member gets a **weekly target** (percentage of total, configurable by admin)
- Example: 200 total weekly points available → Kid's target = 60% = 120 pts
- Targets can differ per member (younger kids get lower targets)

---

## 3. Gamification Layer

### 3.1 Levels & XP
- Members earn **XP** (= points earned) that accumulate over time
- Levels unlock as XP grows:

| Level | XP Required | Title |
|-------|-------------|-------|
| 1 | 0 | Rookie Helper |
| 2 | 100 | Task Apprentice |
| 3 | 300 | Chore Champion |
| 4 | 600 | House Hero |
| 5 | 1,000 | Domestic Legend |
| 6 | 1,500 | Master of the House |
| 7 | 2,500 | Supreme Overlord |
| 8 | 4,000 | Household Deity |
| ... | ... | Custom titles by admin |

### 3.2 Achievements / Badges 🏅
Unlock-once achievements for special milestones:

- **First Steps** — Complete your first task
- **Early Riser** — Complete 5 morning tasks before 7 AM
- **Iron Streak** — 7-day streak on any task
- **Diamond Streak** — 30-day streak
- **Jack of All Trades** — Complete tasks in every category
- **Speed Demon** — 10 speed bonuses earned
- **Team Player** — Help others 5 times
- **Perfectionist** — Hit weekly target 4 weeks in a row
- **Overachiever** — Score 150% of weekly target
- **Night Owl** — Complete all evening tasks for a week
- Custom badges (admin can create)

### 3.3 Leaderboard
- **Weekly Leaderboard** — Resets every Monday
- **All-Time Leaderboard** — Cumulative
- **Category Leader** — Most points in each task category
- Family-only (no global leaderboard in v1)

### 3.4 Rewards Store 🎁
Parents define rewards that kids can "buy" with earned points:

| Example Reward | Cost |
|----------------|------|
| 30 min extra screen time | 50 pts |
| Choose dinner tonight | 100 pts |
| Skip one task (free pass) | 75 pts |
| Movie night pick | 150 pts |
| ₪20 allowance bonus | 200 pts |
| Special outing | 500 pts |
| Custom reward | Custom |

- Points spent in store are **separate** from XP (XP always grows, store uses a "wallet" balance)
- Admin approves redemptions

### 3.5 Shopping List 🛒
- Shared family shopping list — any member can add items
- Each item has: name, quantity (optional), added by, status (pending/done)
- Members can mark items as done while shopping
- Done items show who bought them and when
- Optional: assign a "shopper" for the trip
- Items can have categories: Groceries 🥬, Household 🏠, School 📚, Other
- Clear completed items button
- History of past shopping trips

### 3.6 Profile Image & Avatars
- Each member can **upload a profile photo** or **pick a pre-made avatar**
- Built-in avatar library: cartoon characters, animals, superheroes, emojis
- Unlock avatar accessories with achievements (hats, capes, backgrounds)
- Avatar evolves visually as level increases
- Kids without a phone camera can still have a fun identity via avatars

### 3.6 Family Quests (Cooperative)
- Special tasks the whole family does together
- Example: "Spring Cleaning Quest — Complete 20 tasks this weekend as a family"
- Shared reward if the family hits the goal
- Builds collaboration, not just competition

---

## 4. User Flows

### 4.1 Onboarding
1. Download app → Sign up (email / Google / Apple)
2. **Create Family** or **Join Family** (via invite code)
3. Create Family → Set family name, upload photo
4. Add members → Enter phone number → Sends SMS/WhatsApp invite with deep link
5. Guided setup: Add first 5 tasks from templates (or custom)
6. Set weekly targets per member
7. Optional: Set up reward store

### 4.2 Daily Flow (Kid)
1. Open app → See **Today's Dashboard**
   - Morning/Afternoon/Evening sections
   - Available tasks (unassigned) + My tasks (assigned)
   - Progress bar toward weekly goal
   - Current streak counter
2. **Claim task** → Tap unassigned task → "I'll do it!"
3. **Complete task** → Mark done (optional: take photo proof)
4. **Points awarded** → Animation + sound effect 🎉
5. Check leaderboard → See ranking
6. Browse reward store (optional)

### 4.3 Daily Flow (Parent)
1. Open app → See **Family Dashboard**
   - Overview of all members' progress
   - Pending completions to verify
   - Tasks not yet claimed
2. **Verify completions** → Approve or reject (with note)
3. **Add/edit tasks** as needed
4. **Approve reward redemptions**
5. Weekly: Review stats, adjust targets

### 4.4 Notifications
| Trigger | Who | When |
|---------|-----|------|
| Morning tasks available | All members | Configurable time (e.g., 7 AM) |
| Task reminder (unclaimed) | All members | 2h before deadline |
| Task completed | Admin | Real-time |
| Completion pending approval | Admin | Real-time |
| Weekly target at risk | Member | Thursday if below 50% |
| Achievement unlocked | Member | Real-time |
| Streak about to break | Member | If no task done today by evening (e.g., 6 PM) |
| Streak milestone 🔥 | Member | "You're on a 5-day streak! +10 bonus points! Keep it going!" |
| Streak morning nudge | Member | "Day 4 of your streak! Do one task today to keep it alive 💪" |
| Streak lost 😢 | Member | "Your X-day streak ended. Start a new one today!" |
| Weekly summary | All | Sunday evening |

---

## 5. Screens (MVP)

### 5.1 Screen List

1. **Splash / Onboarding** — Welcome, sign up, create/join family
2. **Home Dashboard** — Today's tasks, progress, streaks
3. **Task Board** — All tasks (filter by: time slot, category, status, assignee)
4. **Task Detail** — Description, points, claim/complete, photo proof
5. **Create/Edit Task** — Form with all task properties
6. **Leaderboard** — Weekly + all-time rankings
7. **Profile** — Avatar, level, XP, badges, stats
8. **Reward Store** — Browse & redeem rewards
9. **Family Settings** — Members, roles, invite, targets
10. **Notifications** — Activity feed
11. **Weekly Report** — Stats & summary per member

### 5.2 Navigation
- **Bottom Tab Bar:** Home | Tasks | Leaderboard | Rewards | Profile
- Admin gets additional "Manage" tab (or gear icon)

---

## 6. Technical Requirements

### 6.1 Platforms
- **iOS** (iPhone, iPad) — iOS 15+
- **Android** — Android 10+
- **Approach:** Cross-platform (React Native or Flutter)

### 6.2 Backend
- **API:** REST or GraphQL
- **Auth:** Firebase Auth (phone number primary, Google/Apple sign-in secondary)
- **Database:** Firestore or PostgreSQL
- **Push Notifications:** Firebase Cloud Messaging (FCM) + APNs
- **Storage:** Cloud storage for photo proofs & avatars
- **Real-time:** WebSocket or Firestore real-time listeners (for instant updates when tasks are completed)

### 6.3 Key Technical Considerations
- **Offline support:** Tasks and completions should sync when back online
- **Multi-timezone:** Family members might be in different locations
- **Parental controls:** Admin can limit features per member role
- **Data privacy:** COPPA compliance (kids under 13), GDPR
- **Recurring task engine:** Cron-like scheduler for daily/weekly task generation

---

## 7. MVP Scope (v1.0)

### ✅ In Scope
- Family creation & invite flow
- Task CRUD (create, read, update, delete)
- Task scheduling (daily, weekly, one-time)
- Time slots (morning, afternoon, evening, anytime)
- Points system with difficulty levels
- Self-assign & complete tasks
- Photo proof (optional)
- Admin approval for completions
- Weekly targets per member
- Basic leaderboard (weekly)
- Levels & XP
- 10 starter achievements
- Basic reward store
- Push notifications (key triggers)
- Weekly summary

### ❌ Out of Scope (v2.0+)
- Family Quests (cooperative challenges)
- Avatar customization & evolution
- Bonus multipliers (streaks, speed, etc.)
- Social features (share achievements outside family)
- Smart suggestions (AI recommends tasks based on patterns)
- Integration with smart home (auto-verify tasks?)
- Multiple families per user
- Web dashboard for parents
- Dark mode
- Localization (multi-language)
- Calendar integration

---

## 8. Monetization (Future)

| Model | Description |
|-------|-------------|
| **Freemium** | Free for 1 family, up to 5 members, 20 tasks |
| **Premium** | Unlimited members, tasks, custom badges, advanced stats — $4.99/month or $39.99/year |
| **Family Pro** | Multiple families, priority support, custom themes — $7.99/month |

No ads. This is a family/kids app — trust matters.

---

## 9. Success Criteria

| Metric | Target (3 months post-launch) |
|--------|-------------------------------|
| Downloads | 10,000+ |
| DAU/MAU ratio | > 40% |
| Avg tasks completed/family/week | > 15 |
| 30-day retention | > 35% |
| App Store rating | > 4.5 |
| Weekly target hit rate | > 60% of members |

---

## 10. Competitive Landscape

| App | Strengths | Weaknesses |
|-----|-----------|------------|
| **OurHome** | Established, chore + rewards | Dated UI, weak gamification |
| **Homey** | Clean design | Limited features, less game-like |
| **S'mores Up** | Good for young kids | Too simple for older kids |
| **Habitica** | Deep gamification (RPG) | Too complex for families, not chore-focused |
| **ChoreMonster** | Fun concept | Discontinued |

**Our Differentiator:** True gamification (levels, achievements, quests) combined with practical family task management. Fun enough for kids to *want* to open it, useful enough for parents to rely on it.

---

## 11. Open Questions

1. **App name?** ✅ **Kibbly**
2. **Age verification?** How to handle COPPA for kids under 13?
3. **Rotating tasks?** Auto-assign or let family decide rotation?
4. **Approval flow?** ✅ Self-approval — each member approves their own tasks (may add parent approval option later)
5. **Negative incentives?** ✅ No — positive reinforcement only. Missed tasks = missed points, no penalties.
6. **Platform priority?** iOS first, then Android? Or simultaneous?
7. **Language?** Hebrew-first or English-first?

---

## 12. Timeline Estimate (Rough)

| Phase | Duration | Deliverables |
|-------|----------|-------------|
| **Design** | 3-4 weeks | Wireframes, UI design, user flows |
| **Backend** | 4-5 weeks | API, DB, auth, notifications |
| **Frontend** | 6-8 weeks | All MVP screens, animations |
| **Integration & QA** | 3-4 weeks | E2E testing, bug fixes |
| **Beta** | 2-3 weeks | Family beta testing, iteration |
| **Launch** | 1 week | Store submission, marketing prep |
| **Total** | ~4-5 months | MVP launch |

---

*This is a living document. Let's iterate.* ⚡
