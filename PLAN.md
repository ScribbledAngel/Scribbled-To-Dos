# Scribbled To-Dos: the plan

<img src="docs/pip.png" alt="Pip, a small cartoon chef with a spatula" width="102">

An Android app that answers one question: **what should I be doing now?**

You open it and Pip, a small and slightly rude chef, gives you one suggestion and a reason. Doing things earns coins, and coins buy your real coffees and energy drinks from a limited weekly pool.

Status: plan only, nothing is built. Numbers marked † are starting guesses to tune.

## 1. What it has to get right

- **One suggestion at a time.** Never a wall of tasks.
- **One tap to answer.** If it needs regular upkeep, it has failed.
- **No guilt.** Nothing is overdue, nothing turns red, no streak breaks. It gets cheekier, not angrier.
- **Fun counts.** Projects, rest and seeing people are suggested and earn coins, just like chores.
- **It can always say why.** Tap a suggestion to see the reason.

Left out on purpose: work jobs, timesheets, due dates, shared accounts, leaderboards.

## 2. The Now screen

```
+--------------------------------------+
|  Coins 35     Coffee 3/5    Cans 2/3 |
|                                      |
|  [Dinner 2/5]  [Washing: 12 min]     |  <- order tickets, 3 at most
|                                      |
|   (Pip)  Evening! You're home and    |
|          it's 5:40. Any leftovers?   |
|                                      |
|   [ Yes ]   [ No ]                   |
|                                      |
|   I'm knackered  |  I've got 20 min  |
+--------------------------------------+
```

Pip either asks a quick question, like the one above, or makes a suggestion. Every suggestion has the same four answers:

| Answer | What happens |
|---|---|
| **Doing it** | Starts a timer and pins an order ticket |
| **Already done** | Logs it, pays the coins, moves on |
| **Not now** | Goes quiet about that one for a few hours |
| **Something else** | Gives the next best suggestion straight away |

### A day with Pip

> **7:30am, home.** Morning! Beans need a water before it gets hot. Five minutes, coffee in hand.
>
> **3pm, out.** Is there protein out for tonight? No? Bold. You're passing the shop, so here's your list.
>
> **5:45pm, home.** Leftovers? No? Stir-fry it is. Rice first, I'll run the timers.
>
> **7:30pm, still light.** Lovely light for the next 40 minutes. Film the garden bit for TikTokmas?
>
> **Sunday, sunny and windy.** It's been 23 days since you washed the sheets. They're basically a houseplant now. Perfect drying day, just saying.
>
> **9:30pm, tired.** You've done plenty. Sit down. That's the suggestion.

## 3. How Pip decides

Plain rules on the phone: quick, works offline, and easy to explain.

**First, rule things out.** Wrong place, wrong time (no vacuuming at 9pm), too long for the time you have, wrong weather, or you just said Not now.

**Then score what's left:**

| Signal | Effect |
|---|---|
| How long since you last did it, against your usual gap | The main driver. Climbs slowly, then levels off so nothing nags forever |
| Next step in something you've started | Big boost: wet washing beats new washing |
| Time-sensitive | Big boost: protein out by mid-afternoon, filming before the light goes |
| Good moment | Boost: windy and dry for sheets, at the shop for the list |
| Energy | Tired favours small jobs and rest |
| Variety | Drops if you've just done three chores in a row, so something fun comes up |

The highest score wins, with a little randomness between close ones so it isn't predictable.

**Usual gaps** start from a guess (sheets 14 days†, washing 5†, bathroom 10†) and drift towards what you really do.

### Chains

Some things are a series of steps, and Pip picks up wherever you are.

- **Dinner:** leftovers? → protein out? → shop or pantry → cook → dishes
- **Washing:** wash → hang → bring in → fold
- **Sheets:** strip → wash → hang → remake the bed (before 10pm, please)
- **TikTokmas video:** idea → film → edit → post

If someone else cooked or did the washing, **Already done** has a "wasn't me" option. It resets the clock without paying coins.

## 4. Coffees and energy drinks

These are real drinks. Each week has a fixed pool, and you earn your way through it.

### How it works

1. **Set the pool.** For example 5 coffees and 3 energy drinks a week†. It refills on Monday.
2. **Do things, earn coins.**
3. **Spend coins on a drink when you have it.** Tap the cup or can, it comes out of the pool, and Pip toasts you.
4. **When the pool is empty, it's empty.** No amount of coins buys a fourth can.

| Earn | Coins† |
|---|---|
| Quick job, under 10 minutes | 5 |
| Medium job, or a project step | 10 |
| Big job, or a cooked dinner | 20 |
| Taking a rest when Pip suggests it | 5 |

| Spend | Coins† |
|---|---|
| Coffee | 20 |
| Energy drink | 40 |

The whole pool costs 220 coins. That's roughly three cooked dinners (60), eight quick jobs (40), eight medium jobs or project steps (80) and two big jobs (40). **A normal week should earn nearly all of it**; the prices get tuned to your real weeks after the trial.

### The rules that keep it honest

- **Pool changes start next Monday.** No topping up on a bad Thursday.
- **Coins carry over, drinks don't.** You can't save up for a nine-can weekend.
- **Unused drinks become stars** (section 5), so skipping one is a win too.
- **"Had one anyway" is always there.** It comes off the pool with no debt and no lecture, so the count stays true. If the pool is empty, it's just logged.
- **No farming.** A chore pays full coins only once at least half its usual gap has passed.
- **A caffeine cut-off**, 2pm†. After that Pip raises an eyebrow, but it's your call.
- **Tired never means "have a can".** Pip suggests a smaller job or a rest, and never pushes a drink.

Optional: **first coffee of the day is free**, meaning it uses the pool but costs no coins. On by default, because nobody should have to do dishes to earn the coffee that makes dishes possible.

> **Pip:** That's the sheets done. 20 coins. You can afford a coffee, and frankly so can the sheets.
>
> **Pip:** Last can of the week and it's Wednesday. Your funeral, chef.

## 5. The game

Two things to collect, with different jobs:

- **Coins** are spent on drinks.
- **Stars** are never spent. They add up and unlock things.

### Borrowed from Overcooked

- **Order tickets.** Things in progress sit along the top as tickets, three at most.
- **Dinner rush.** Pick a dinner and Pip calls the steps, with a timer for each pan so it all lands together. Loud, silly and optional.
- **Star ratings.** Dinner rushes and timed jobs get one to three stars against *your own* best. One star is still a star.
- **Combos.** Finish the next step of a chain promptly, such as hanging the washing before it goes musty, for bonus coins.
- **A map.** Stars open new places for Pip: the garden kitchen, a food truck, a film set, a December-only Christmas kitchen.

### Borrowed from Habitica

- **Real rewards you set yourself.** This is where the drinks fit. You could add others later, such as a takeaway or a new plant.
- **Outfits.** Hats, aprons and spatulas for Pip. The spatula upgrades matter enormously.
- **Friendly monsters.** Let the washing build up and Laundry Mountain appears. Every load knocks some off.
- **Quests.** A project becomes a short adventure, such as "Bank five TikTokmas videos".

### Not borrowed

- Habitica's lost health and penalties for missed days. Monsters here never hit back.
- Overcooked's failing a level. The rush can go wrong and dinner still counts.
- Any of their art, names, characters or music. The ideas are inspiration; everything in the app is original.

### Who Pip is

Pip is a small chef with a big hat, a teal apron and **one hand**. He lost the other one cooking. The hand he has left holds the spatula.

- **It's part of how he's drawn.** Every pose, outfit and animation has one hand, always. No outfit quietly gives him a second one.
- **How it happened changes every time.** Ask and you get a different story: a mandoline, a lobster with a grudge, "the Great Crumble of '09". Collecting them all is a hidden goal.
- **He makes the jokes about it.** "Could you give me a hand? No, really." It also makes him the authority on knife safety during a dinner rush.
- **Outfits can play with it:** a whisk, a ladle or a pirate hook attachment, unlocked with stars.

### Pip's cheekiness

A slider from **Polite** to **Cheeky** to **Gordon**. The same line, about sheets at 23 days:

| Level | Line |
|---|---|
| Polite | Might be a nice day to wash the sheets. |
| Cheeky | 23 days. They're basically a houseplant now. |
| Gordon | TWENTY-THREE DAYS. That's not a bed, that's a compost bin! |

Pip teases about the *sheets*, never about you. Pip softens automatically when you've said you're tired, or when you've been away.

## 6. Your projects

Each project has a photo, where you left off, and the next tiny step.

### Gardening

- Watering, weeding, planting, feeding and picking, based on weather and season for your hemisphere.
- Each plant or bed gets its own watering rhythm, and rain counts as watering.
- A photo now and then builds a then-and-now view.

### TikTokmas

- A board showing how many videos are at idea, film, edit and post.
- A countdown to 1 December and a **banked** count against a target of 24†.
- A gentle pace for the whole year. From January, 24 videos is only about two a month.
- Filming suggested in good light, editing on the couch in the evening.
- Quick idea capture: tap, say it or type it, done.

### Where they meet

The garden makes good videos. Before a photogenic job, Pip asks once: "Film this one?" Saying yes also moves a TikTokmas video along.

## 7. The four screens

| Screen | What it shows |
|---|---|
| **Now** | Pip, your order tickets, coins and drinks |
| **Home** | A cartoon house and garden showing how things are: laundry pile, full fridge, happy beans, this week's cups and cans on the shelf |
| **Projects** | The garden and TikTokmas |
| **Look back** | The dashboard: where your time went, jobs done, PBs, project progress, and drinks earned against drinks had |

**Time keeping** is just what Doing it and Done record. No categories and no forms. If a timer has clearly been forgotten, Pip asks once and offers a sensible guess.

## 8. How it's built

| Part | Choice | Why |
|---|---|---|
| App | Flutter | Already set up here and used for ScribbledAngel Studio. Good at playful animation |
| Storage | SQLite on the phone, through Drift | Works offline, no account needed |
| Deciding | Plain Dart, separate from the screens | Can be tested without a phone |
| Pip's lines | A data file, by situation and cheekiness | New jokes without touching the logic |
| Reminders | Local notifications | No server needed |
| Place | Home, shop and work areas you set | Only needs "which one am I in?" |
| Weather | A free forecast service such as Open-Meteo | Check its terms when we get there |
| Install | APK straight onto the phone | No Play Store needed |

The earlier outline said React Native with Expo. Flutter replaces it because it's already on this PC and in use.

### What gets stored

- **Activity:** name, usual gap, length, places, noise, energy, coin value
- **Chain:** its steps, and which one you're on
- **Log:** what, when, how long, who did it, coins earned
- **Project:** photo, next step, and its own items (plants or videos)
- **Drinks:** weekly pool, each drink had, and whether it was bought or "had anyway"
- **Settings:** cheekiness, quiet hours, daily reminder limit, cut-off time

Coin balances are worked out from the log rather than stored separately, so they can't drift out of step.

### Privacy

- Everything lives on the phone. No account, no tracking.
- Weather needs a rough location, so it sends one rounded to about 10 km and nothing else.
- Export and import to a file from the first version, so a lost phone doesn't mean lost history.
- If free typing with Claude is added, it sends only what that message needs. It also needs a small server to keep the key off the phone, and has a running cost.

### Reminders

Three a day at most†, none in quiet hours, and none at work. Pan and washing timers don't count towards the limit.

## 9. Order of work

### Stage 1: Pip works

- Now screen with the four answers, "I'm knackered" and "I've got 20 minutes"
- You tap **Home**, **Out** or **Work** yourself
- Dinner, washing and sheets chains, plus about 10 chores
- Garden and TikTokmas as simple next steps
- **Coins and the weekly drinks pool**
- Timers, the washing-finished reminder, and export

**Done when:** it's on your phone and can run a whole day, from morning coffee to dishes, without needing the internet.

### Stage 2: use it for two weeks

Build nothing new; fix what's annoying. Then check:

- Are you still opening it without being reminded?
- Is the first suggestion right more often than not?
- Did a normal week earn most of the pool? Adjust prices if not.

**If you've stopped opening it, stop and rethink here** before building the rest.

### Stage 3: projects and Look back

Garden beds and photos, the TikTokmas board, the dashboard and PBs.

### Stage 4: it notices things

Automatic place, weather, good-light times and smarter reminders.

### Stage 5: the full game

Dinner rush, the cartoon house, stars, the map, outfits, monsters and quests.

### Stage 6: extras

Home-screen widget, free typing with Claude, more rewards.

TikTokmas 2027 starts on 1 December, so the board in stage 3 is worth having early in the year, while there's time to bank videos.

## 10. What could go wrong

| Risk | What we do about it |
|---|---|
| It becomes another thing to keep updated | One-tap answers, few questions, and stage 2 as a real stopping point |
| Suggestions feel wrong | Every one can say why, and Something else teaches it |
| The drinks feel like a punishment | A normal week earns nearly all of them, the first coffee is free, no debt |
| It nudges you to drink more | A fixed ceiling, stars for unused drinks, and Pip never pushes one |
| Pip's jokes wear thin | Lots of lines, no repeats close together, and a slider |
| Android stops background reminders | Test on your actual phone in stage 1 |

## 11. To settle before stage 1

None of these block the plan. The default applies unless you say otherwise.

| Question | Default |
|---|---|
| How many coffees and energy drinks a week? | 5 coffees, 3 energy drinks |
| Is the first coffee of the day free? | Yes |
| Caffeine cut-off time? | 2pm |
| How many TikTokmas videos? | 24 |
| Starting cheekiness? | Cheeky |
| Pip's artwork | The picture here is only about 100 pixels wide, so Pip needs redrawing at full size, one hand and all, with a few expressions |
