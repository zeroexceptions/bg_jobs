# Background Jobs (Sidekiq)

This app processes background work with **Sidekiq 8** backed by **Redis**, plus
**sidekiq-cron** for recurring (scheduled) jobs. This document explains how jobs
are enqueued, the methods available for enqueuing, the jobs that exist in this
codebase, and how to run and observe everything.

---

## Contents

- [Stack & configuration](#stack--configuration)
- [How to run it](#how-to-run-it)
- [The Sidekiq Web UI (and its tabs)](#the-sidekiq-web-ui-and-its-tabs)
- [Enqueuing methods, in depth](#enqueuing-methods-in-depth)
- [ActiveJob vs. native Sidekiq](#activejob-vs-native-sidekiq)
- [Recurring / cron jobs](#recurring--cron-jobs)
- [Jobs in this codebase](#jobs-in-this-codebase)
- [The newsletter pipeline](#the-newsletter-pipeline)
- [Conventions & gotchas](#conventions--gotchas)

---

## Stack & configuration

| Concern | Where | Notes |
|---------|-------|-------|
| Job processor | `sidekiq (8.0.8)` | `include Sidekiq::Job` in each job class |
| Recurring jobs | `sidekiq-cron (2.4.0)` | Schedule in `config/schedule.yml` |
| Backing store | Redis | `REDIS_URL`, default `redis://localhost:6379/0` |
| Server config | [config/sidekiq.yml](config/sidekiq.yml) | concurrency, retries, queues |
| Boot hook | [config/initializers/sidekiq.rb](config/initializers/sidekiq.rb) | loads cron schedule on server startup |
| Web dashboard | [config/routes.rb](config/routes.rb) | mounted at `/sidekiq` |

`config/sidekiq.yml`:

```yaml
:concurrency: <%= ENV.fetch("SIDEKIQ_CONCURRENCY", 5) %>   # threads per process
:max_retries: 5
:queues:
  - default                                                # only queue in use
:redis:
  url: <%= ENV.fetch("REDIS_URL", "redis://localhost:6379/0") %>
```

All jobs currently run on the single **`default`** queue.

---

## How to run it

Background jobs only run when the **Sidekiq server process** is up — `rails server`
alone is not enough.

```bash
# 1. Redis must be running
redis-server

# 2. Rails web app (Puma)
bin/rails server

# 3. Sidekiq worker process (this is what actually runs jobs + loads cron)
bundle exec sidekiq
```

The cron schedule in `config/schedule.yml` is loaded on Sidekiq's `:startup`
hook, so **restart Sidekiq after editing the schedule**.

---

## The Sidekiq Web UI (and its tabs)

Mounted at **`/sidekiq`** (e.g. `http://localhost:4005/sidekiq`).

| Tab | URL | What it shows |
|-----|-----|---------------|
| **Cron** | `/sidekiq/cron` | Recurring jobs registered by sidekiq-cron (e.g. `heartbeat`) |
| **Scheduled** | `/sidekiq/scheduled` | One-off future jobs from `perform_in` / `perform_at` waiting for their run time |
| **Queues / Busy** | `/sidekiq/queues` | Jobs enqueued right now, waiting or executing |
| **Retries / Dead** | `/sidekiq/retries` | Failed jobs awaiting retry, or exhausted jobs |

> **Cron jobs do _not_ appear under "Scheduled".** That tab is only for jobs you
> pushed into the future with `perform_in` / `perform_at`. Recurring cron jobs
> live under the **Cron** tab and are enqueued straight onto a queue when their
> time hits — so they only flash through **Queues/Busy** for a moment.

---

## Enqueuing methods, in depth

All of these are **class methods** on any class that does `include Sidekiq::Job`.
They all push a JSON payload into Redis; they differ only in *when* the job
becomes eligible to run.

> **Arguments are serialized to JSON.** Only pass simple types (String, Integer,
> Boolean, nil, Array, Hash). **Never pass an ActiveRecord object** — pass its
> `id` and re-load inside `perform`. This codebase always passes ids.

### `perform_async(*args)` — run as soon as possible

```ruby
NewsletterDeliveryJob.perform_async(recipient.id)
```

- Enqueues immediately; a free worker picks it up in milliseconds.
- Returns the job id (JID), or `nil` if client middleware halted it.
- The workhorse — the default choice.

### `perform_in(interval, *args)` — run after a *relative* delay

```ruby
NewsletterCampaignJob.perform_in(1.minute, campaign.id)
DelayedGreetingJob.perform_in(30, "Haider")   # 30 seconds
```

- First arg is a duration (`5.minutes`) or a raw number of **seconds**.
- Lands in Redis's **scheduled set** (visible in the "Scheduled" tab); an internal
  poller promotes it to a real queue once due.

### `perform_at(timestamp, *args)` — run at an *absolute* time

```ruby
DelayedGreetingJob.perform_at(1.hour.from_now, "X")
```

- First arg is a `Time`/`DateTime`.
- **Alias of `perform_in`** — same scheduled set, same poller. Use `perform_at`
  for concrete clock times, `perform_in` for offsets.

> Neither guarantees exact timing — only "not before" that time. Don't rely on
> second-level precision.

### `perform_bulk(array_of_arg_arrays)` — enqueue many at once

```ruby
NewsletterDeliveryJob.perform_bulk([[1], [2], [3]])   # 3 jobs, one arg each
```

- One Redis round-trip for a whole batch — far faster than N `perform_async`
  calls when fanning out thousands of jobs.
- Each element is one job's argument array.

### `set(options)` — override per-enqueue options, then enqueue

```ruby
NewsletterDeliveryJob.set(queue: "critical").perform_async(id)
NewsletterDeliveryJob.set(queue: "low", retry: 3).perform_in(5.minutes, id)
```

- Returns a proxy; chain any of `perform_async` / `perform_in` / `perform_at` /
  `perform_bulk`. Overrides `queue`, `retry`, etc. for this one enqueue.

### `perform` (instance method) — the work itself

The one method **you write**. The worker instantiates the job and calls
`perform` with the deserialized args. Everything above schedules a future call
to this.

### `perform_inline` — run *now*, synchronously

```ruby
NewsletterDeliveryJob.perform_inline(recipient.id)
```

- Bypasses Redis and runs `perform` in the current thread. Handy in scripts,
  rake tasks, or debugging.

### `sidekiq_options` — class-level config (not an enqueue method)

```ruby
sidekiq_options queue: :default, retry: 5
```

Sets defaults for every enqueue of the class (queue, retry count, etc.).

---

## ActiveJob vs. native Sidekiq

This app mixes **both** styles. Native Sidekiq is used for the newsletter
pipeline; ActiveJob is used by `JobScheduler`.

| Native Sidekiq | ActiveJob equivalent |
|----------------|----------------------|
| `Job.perform_async(a)` | `Job.perform_later(a)` |
| `Job.perform_in(5.min, a)` | `Job.set(wait: 5.minutes).perform_later(a)` |
| `Job.perform_at(t, a)` | `Job.set(wait_until: t).perform_later(a)` |
| — | `Job.perform_now(a)` (synchronous) |

Differences:

- **Class**: native does `include Sidekiq::Job`; ActiveJob subclasses `ApplicationJob < ActiveJob::Base`.
- **Arguments**: ActiveJob supports GlobalID (you *may* pass an AR record, auto
  serialized/reloaded). Native Sidekiq cannot — pass the id.
- **Features**: native exposes Sidekiq specifics (`perform_bulk`,
  `sidekiq_options`, retries-exhausted hook) directly; ActiveJob is portable
  across backends.

> Recommendation: prefer one style per feature. The newsletter code uses native
> Sidekiq (the right call for Sidekiq-specific features).

---

## Recurring / cron jobs

Defined in [config/schedule.yml](config/schedule.yml), loaded by
[config/initializers/sidekiq.rb](config/initializers/sidekiq.rb) on the Sidekiq
server's `:startup` hook.

```yaml
heartbeat:
  cron: "* * * * *"        # every minute (min hour day month day-of-week)
  class: "HeartbeatJob"
  queue: default
  description: "Demo recurring job — logs a heartbeat every minute"
```

- View / trigger these under **`/sidekiq/cron`**.
- Standard 5-field cron syntax; sidekiq-cron also accepts `"every 1m"` style
  strings.
- Restart Sidekiq to pick up schedule changes.

---

## Jobs in this codebase

| Job | API | Queue / retry | Purpose |
|-----|-----|---------------|---------|
| [NewsletterCampaignJob](app/jobs/newsletter_campaign_job.rb) | native | default / 3 | Orchestrator: fans out one delivery job per user |
| [NewsletterDeliveryJob](app/jobs/newsletter_delivery_job.rb) | native | default / 5 | Delivers one email, advances the campaign |
| [HeartbeatJob](app/jobs/heartbeat_job.rb) | native | default / 0 | Cron demo: logs a heartbeat every minute |
| [DelayedGreetingJob](app/jobs/delayed_greeting_job.rb) | native | default / 3 | Demo of `perform_in` / `perform_at` one-shot delay |
| [JobScheduler](app/jobs/job_scheduler.rb) | ActiveJob | default | Demo: runs Job1/2/3, re-schedules itself in 1 min |

---

## The newsletter pipeline

The real feature. Sending is **explicit** — creating a `Newsletter` never sends
anything on its own (so seeds/imports/console/tests can't blast the user base).

```
Newsletter#publish!            # user clicks "Publish" (idempotent)
  └─ Newsletter#deliver!       # creates a pending NewsCampaign
       └─ NewsletterCampaignJob.perform_in(1.minute, campaign.id)   # orchestrator
            ├─ sets campaign -> :processing, total_users = User.count
            └─ for each user:
                 find_or_create_by! NewsRecipient (unique index)
                 NewsletterDeliveryJob.perform_async(recipient.id)  # one per user
                      ├─ no-op unless recipient.pending?   (idempotent)
                      ├─ NewsletterMailer.send_newsletter(...).deliver_now
                      ├─ recipient -> :sent
                      └─ advance_campaign: atomically bump processed_users;
                         mark campaign :completed when all recipients are terminal
```

**Retry / idempotency design:**

- `NewsletterCampaignJob` (retry 3) uses `find_or_create_by!` guarded by a unique
  index, so a retry never creates duplicate recipients.
- `NewsletterDeliveryJob` (retry 5) returns early unless the recipient is still
  `pending`, so a retry-after-success (or duplicate enqueue) sends no second
  email.
- `total_users` is set **before** any delivery job is enqueued, so the completion
  check can't fire prematurely.
- `advance_campaign` uses `increment_counter` (`SET x = x + 1`) — no lost updates
  under concurrency.
- `sidekiq_retries_exhausted` marks a recipient `:failed` (with a truncated error)
  after the final retry and still advances the campaign so it can reach
  `:completed`.

---

## Conventions & gotchas

- **Pass ids, not objects.** Native Sidekiq serializes args to JSON.
- **Design jobs to be idempotent** — Sidekiq guarantees *at-least-once*, not
  exactly-once, execution. Both newsletter jobs guard against duplicate work.
- **Start the Sidekiq process**, not just `rails server`, or nothing runs and no
  cron is registered.
- **Restart Sidekiq after editing `config/schedule.yml`** (schedule loads on
  startup).
- **Cron jobs are under `/sidekiq/cron`, not `/sidekiq/scheduled`.**
- `Newsletter#deliver!` currently enqueues with a **1-minute delay**
  (`perform_in(1.minute, ...)`), so a published newsletter starts sending about a
  minute later, not instantly.
