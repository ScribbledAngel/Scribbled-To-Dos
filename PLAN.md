# Scribbled To-Dos: the plan

<img src="docs/pip.png" alt="Pip, a small cartoon chef with a spatula" width="102">

An Android app that answers one question: **what should I be doing now?**

You open it and Pip, a small and slightly rude chef, gives you one suggestion and a reason. Doing things earns coins, and coins buy treats you've chosen yourself, plus real coffees and energy drinks from a limited weekly pool.

Pip isn't only there to keep the house going. He's there to help you make progress towards the life you want: the dog, the garden, the things you make, and proper rest.

**Status:** stage 1 is built. Next is the two-week trial. Numbers marked † are starting guesses to tune.

## 1. What it has to get right

- **One suggestion at a time.** Never a wall of tasks.
- **One tap to answer.** If it needs regular upkeep, it has failed.
- **No guilt.** Nothing is overdue, nothing turns red, no streak breaks. It gets cheekier, not angrier.
- **Fun counts.** Mochi, projects, rest and seeing people are suggested and earn coins, just like chores.
- **Five parts of life, not five lists.** Home, Mochi, garden, creative projects and wellbeing. Pip picks between them, and any of them can be switched off.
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
| I've got...  Knackered  Brain's full |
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
| Energy | Knackered favours gentle things and rest. Full of beans brings up the big jobs |
| Headspace | "Brain's full" puts off anything that needs decisions |
| Time free | Only offers what fits |
| Variety | Three chores in a row brings up something fun, and the same part of life twice running is enough |

How you feel is only ever what you tell Pip. He never guesses it, and it wears off overnight.

The highest score wins, with a little randomness between close ones so it isn't predictable.

**Usual gaps** start from a guess (sheets 14 days†, washing 5†, bathroom 10†) and drift towards what you really do.

### Chains

Some things are a series of steps, and Pip picks up wherever you are.

- **Dinner:** leftovers? → protein out? → shop or pantry → cook → dishes
- **Washing:** wash → hang → bring in → fold
- **Sheets:** strip → wash → hang → remake the bed (before 10pm, please)
- **TikTokmas video:** idea → film → edit → post

If someone else cooked or did the washing, **Already done** has a "wasn't me" option. It resets the clock without paying coins.

## 4. Coins, treats and drinks

Coins never expire. Rest and fun earn them too.

| Earn | Coins† |
|---|---|
| Quick job, under 10 minutes | 5 |
| Medium job, or a project step | 10 |
| Big job, a cooked dinner, or a video filmed or edited | 20 |
| Taking a rest when Pip suggests it | 5 |

### Treats

You make up your own rewards and prices. Pip's shop starts with:

| Treat | Coins† |
|---|---|
| Guilt-free hobby time | 40 |
| Movie night | 80 |
| New plant | 100 |
| 3D printing treat | 100 |
| A proper adventure | 200 |

A treat doesn't have to cost real money.

### The drinks pool

These are real drinks: **5 coffees and 3 energy drinks a week**, refilled on Monday.

| Drink | Coins† |
|---|---|
| First coffee of the week | Free |
| Coffee | 20 |
| Energy drink | 40 |

When the pool is empty, it's empty. No amount of coins buys a fourth can. After the free coffee, the whole pool costs 200 coins, which is about what a normal week earns. Prices get tuned after the trial.

### The rules that keep it honest

- **Pool changes start next Monday.** No topping up on a bad Thursday.
- **Coins carry over, drinks don't.** You can't save up for a nine-can weekend.
- **Unused drinks become stars** once stars arrive, so skipping one is a win too.
- **"Had one anyway" is always there.** It comes off the pool with no debt and no lecture, so the count stays true. If the pool is empty, it's just logged.
- **No farming.** A chore pays full coins only once at least half its usual gap has passed.
- **A caffeine cut-off at 2pm.** After that Pip raises an eyebrow, but it's your call.
- **Tired never means "have a can".** Pip suggests something gentle or a rest, and never pushes a drink.

> **Pip:** That's the sheets done. 10 coins. Movie night's getting closer.
>
> **Pip:** Last can of the week and it's Wednesday. Your funeral, chef.

## 5. The game

Two things to collect, with different jobs:

- **Coins** are spent in Pip's shop.
- **Stars** are never spent. They add up and unlock things.

### Borrowed from Overcooked

- **Order tickets.** Things in progress sit along the top as tickets, three at most.
- **Dinner rush.** Pick a dinner and Pip calls the steps, with a timer for each pan so it all lands together. Loud, silly and optional.
- **Star ratings.** Dinner rushes and timed jobs get one to three stars against *your own* best. One star is still a star.
- **Combos.** Finish the next step of a chain promptly, such as hanging the washing before it goes musty, for bonus coins.
- **A map.** Stars open new places for Pip: the garden kitchen, a food truck, a film set, a December-only Christmas kitchen.

### Borrowed from Habitica

- **Real rewards you set yourself.** Movie nights, new plants, adventures, and the drinks.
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

## 6. Mochi

Mochi is the dog, and Pip is very fond of her. She gets short, regular sessions rather than a schedule:

- sniff walks, going somewhere new, and play
- hiding treats, and the button game
- recall, settling on her mat, noises and visitors, and a little alone time
- a good brush

**One session at a time.** After something with Mochi, Pip leaves her be for a few hours. A session you didn't do is never late or missed; it just becomes a nicer idea.

**Later, a progress board:** recall success, how long she settles, how visitors go, comfortable alone time, and which buttons she uses.

## 7. Projects

Each project is **Active**, **Parked** or **Finished**.

- **Three or four active at most.** Park as many as you like.
- **Every active project has one next step** of 5 to 45 minutes.
- **Finishing beats starting.** Pip leans towards the project that's closest to done.

For example: test-print one part, crochet one section, take three themed photos, prepare one garden bed, organise one shelf.

Until this is built, 3D printing, crochet and photos are simple suggestions.

### Garden

- Watering, weeding, planting, feeding and picking, following your season.
- Later: each bed gets its own rhythm, rain counts as watering, and photos build a then-and-now view.

### TikTokmas

- **All 24 videos are filmed**, so Pip only suggests editing. He'll bring back ideas and filming when there's room for more.
- A board shows how many are at idea, filmed, banked and posted, with a countdown to 1 December.
- In December he suggests posting one a day.

### Where they meet

The garden and Mochi both make good videos. When there's a video to film, Pip can suggest doing the two together.

## 8. Balance and the weekly reset

**Balance** looks at variety, not how much you got done: moving, making, seeing people, being outdoors, Mochi, and resting. If a week has been all house, Pip suggests something fun. If it's been all go, he suggests an early night. There's no score to fail.

**The Sunday reset** takes five minutes at most:

1. A look at what you did, including the small things
2. Which projects you fancy this week
3. A few priorities, not a schedule
4. Weather for the garden and outings
5. Lunches to prep, and the shopping list for them

Skip it and nothing happens.

## 9. The screens

| Screen | What it shows |
|---|---|
| **Now** | Pip, your order tickets, coins and drinks |
| **Home** | A cartoon version of your house, garden and Mochi showing how things are: the laundry pile shrinks, the beds fill in, projects sit around the house |
| **Projects** | What's active, parked and finished |
| **Look back** | The dashboard: where your time went, jobs done, PBs, project progress, and drinks earned against drinks had |

Stage 1 has Now, TikTokmas, Shopping and More. The others arrive in the stages below.

**Time keeping** is just what Doing it and Done record. No categories and no forms. If a timer has clearly been forgotten, Pip asks once and offers a sensible guess.

## 10. How it's built

| Part | Choice | Why |
|---|---|---|
| App | Flutter | Already set up here and used for ScribbledAngel Studio. Good at playful animation |
| Storage | SQLite on the phone | Works offline, no account needed |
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
- **Project:** state, photo, next step, and its own items (beds or videos)
- **Rewards:** what you've made up, and what you've bought
- **Drinks:** weekly pool, each drink had, and whether it was bought or "had anyway"
- **Settings:** cheekiness, cut-off time, and which parts of life are on

Coin balances are worked out from the log rather than stored separately, so they can't drift out of step.

### Privacy

- Everything lives on the phone. No account, no tracking.
- Weather needs a rough location, so it sends one rounded to about 10 km and nothing else.
- Export and import to a file from the first version, so a lost phone doesn't mean lost history.
- If free typing with Claude is added, it sends only what that message needs. It also needs a small server to keep the key off the phone, and has a running cost.

### Reminders

Three a day at most†, none in quiet hours, and none at work. Pan and washing timers don't count towards the limit.

## 11. Order of work

### Stage 1: Pip works (built)

- Now screen with the four answers, undo, and "wasn't me"
- Energy, headspace and free time. You tap **Home**, **Out** or **Work** yourself
- Dinner, washing and sheets chains, and about 12 chores
- Simple suggestions for Mochi, the garden, hobbies, TikTokmas and wellbeing
- Coins, treats and the weekly drinks pool
- Pan timers, the washing-finished reminder, backup and restore

### Stage 2: use it for two weeks

Build nothing new; fix what's annoying. Then check:

- Are you still opening it without being reminded?
- Is the first suggestion right more often than not?
- Did a normal week earn most of the pool, with some left for a treat?

**If you've stopped opening it, stop and rethink here** before building the rest.

### Stage 3: Mochi, exercise and meals

Mochi's progress board, exercise that fits your energy, and Sunday lunch prep.

### Stage 4: projects

Active, parked and finished projects, garden beds, and suggestions you can add and edit yourself.

### Stage 5: looking back

The Sunday reset, balance, the dashboard, PBs and stars.

### Stage 6: it notices things

Weather, automatic place, good-light times, the cartoon house and a home-screen widget.

### Stage 7: the full game

Dinner rush, the map, outfits, monsters, quests, and adding ideas by voice.

Free typing with Claude stays optional. Nothing important should ever need a server or a subscription.

## 12. What could go wrong

| Risk | What we do about it |
|---|---|
| It becomes another thing to keep updated | One-tap answers, few questions, and stage 2 as a real stopping point |
| Suggestions feel wrong | Every one can say why, and Something else teaches it |
| The drinks feel like a punishment | A normal week earns nearly all of them, the first is free, no debt |
| It grows forever | One stage at a time, and parts of life can be switched off |
| It nudges you to drink more | A fixed ceiling, other treats to save for, and Pip never pushes one |
| Pip's jokes wear thin | Lots of lines, no repeats close together, and a slider |
| Android stops background reminders | Test on your actual phone in stage 1 |
