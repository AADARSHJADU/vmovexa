# Government Portal API Integration Guide

> **Audience:** Government mobile/web app developers
>
> **Role:** `ROLE-GOVT-AGENCY`
>
> **Base URL:** `https://api.vmovexa.com/api/v1`
>
> **Local URL:** `http://localhost:4000/api/v1`
>
> **Authentication:** `Authorization: Bearer <access_token>` (send `X-Client-Type: app` on login/refresh/session operations)
>
> **Updated:** 2026-12-15
>
> **Source:** Current backend routes, Joi validation schemas, campaign/advertisement/slot/geofence/emergency/fleet services, and permission registry

This guide contains **Government Portal** integration details (PSA campaigns, multi-screen geo-fencing, emergency overrides, agency directories, billing, and compliance reporting). **Super Admin-only** actions are explicitly marked and must not be exposed as government-agency actions.

---

## 1. Response format and errors

Successful responses generally use:

```json
{
  "success": true,
  "message": "Optional message",
  "data": {},
  "meta": {
    "requestId": "<request correlation id>"
  }
}
```

| HTTP status | Meaning |
|---|---|
| `400` | Invalid state transition or business rule rejection |
| `401` | Missing/expired token |
| `402` | Payment or sanction clearance required |
| `403` | Missing capability or tenant/agency ownership violation |
| `404` | Record unavailable in the current agency/tenant scope |
| `409` | Screen, area, inventory, schedule, or active-emergency conflict |
| `422` | Joi request validation failure (`errors[].field`) |

**Tenancy & Agency Ownership:**

- Agency and tenant scope derive from the authenticated JWT (`GovernmentAgency.user_id === req.user.id`). Do not trust or spoof a client-selected tenant ID.
- If a signed-in `ROLE-GOVT-AGENCY` user creates a campaign or emergency broadcast before a `GovernmentAgency` profile row exists, the backend auto-provisions one linked to `req.user.id`.
- Accessing another government agency's campaign returns `403`.

---

## 2. Government permissions

| Backend capability | Government permission (`ROLE-GOVT-AGENCY`) |
|---|---|
| `dashboard.kpis` | `government.dashboard.view` |
| `campaigns.read` | `government.campaigns.view` |
| `campaigns.create` | `government.campaigns.create` |
| `campaigns.update` | `government.campaigns.update` |
| `campaigns.delete` | `government.campaigns.delete` |
| `campaigns.submit` | `government.campaigns.create` |
| `campaigns.run` | `government.campaigns.update` |
| `campaigns.pay` | `government.campaigns.update` |
| `campaigns.analytics` | `government.analytics.view` or `government.dashboard.view` |
| `tracking.read` | `government.tracking.view` |
| `emergency.read` | `government.emergency.view` |
| `emergency.create` | `government.emergency.create` |
| `emergency.update` | `government.emergency.update` |
| `emergency.revoke` | `government.emergency.revoke` |
| `emergency.delete` | `government.emergency.delete` |
| `reports.read` | `government.reports.view` |
| `reports.create` / `reports.delete` / `exports.run` | `government.reports.export` |
| `billing.read` | `government.billing.view` |

---

## 3. Government campaign & portal APIs

All paths below are prefixed with `/api/v1`.

### 3.1 Campaign CRUD & lifecycle controls

| Method | Endpoint | Capability | Purpose |
|---|---|---|---|
| `GET` | `/campaigns` | `campaigns.read` | List agency-scoped campaigns (`ownerType=government` recommended) with `advertisements` & `advertisement_configurations` |
| `GET` | `/campaigns/:id` | `campaigns.read` | Campaign detail, media, `advertisement_configurations`, targeting, HDMI screen layout & delivery summary |
| `POST` | `/campaigns` | `campaigns.create` | Create PSA campaign (`inventory` or `geofence`, optionally with independent `advertisement_configurations`) |
| `PATCH` / `PUT` | `/campaigns/:id` | `campaigns.update` | Update non-live/non-completed campaign (`409` if `live` or `completed`) |
| `DELETE` | `/campaigns/:id` | `campaigns.delete` | Delete a **`draft`** campaign (`403` for non-draft) |
| `POST` | `/campaigns/:id/submit` | `campaigns.submit` | Submit `draft` or `rejected` campaign for Super Admin approval (idempotent if already `pending_approval`) |
| `POST` | `/campaigns/:id/start` | `campaigns.run` | Start/resume eligible cleared/paid campaign |
| `POST` | `/campaigns/:id/stop` | `campaigns.run` | Pause campaign (`status: "paused"`, `manual_pause: true`) |
| `POST` | `/campaigns/:id/pause` | `campaigns.run` | Alias of `/stop` |
| `POST` | `/campaigns/:id/end` | `campaigns.run` | End campaign permanently & release slots (`status: "completed"`) |
| `POST` | `/campaigns/:id/complete` | `campaigns.run` | Alias of `/end` |
| `POST` | `/campaigns/:id/approve` | **Super Admin-only** | Approve campaign; auto-clears `budget <= 0` PSAs (`payment_status: "paid"`), issues clearance invoice & QR |
| `POST` | `/campaigns/:id/reject` | **Super Admin-only** | Reject campaign with `reason` & release slots |
| `POST` | `/campaigns/:id/verify` | **Super Admin-only** | Canonical verify & approve path (`verifyCampaign`) |

**Zero-Budget Clearance vs. Paid PSA Settlement:**

- When `budget <= 0` (`owner_type: "government"` or `type: "government_psa"`), Super Admin approval (`/approve` or `/verify`) automatically marks `payment_status: "paid"`, `schedule_status: "scheduled"`, generates a paid zero-value `psa_spend` `Invoice`, creates a `GstRecord`, and activates a `VMX-GOV-QR-...` `CampaignQrCode`.
- For paid (`budget > 0`) campaigns, settlement follows `/campaigns/:id/share-payment-link`, `/campaigns/:id/record-offline-payment`, or checkout clearance before broadcast starts.

### 3.2 Targeting, analytics, tracking, media & reporting

| Method | Endpoint | Guard / Capability | Purpose |
|---|---|---|---|
| `POST` | `/campaigns/targeting/preview` | `campaigns.read` | Preview eligible devices & current vehicle GPS states inside geofences |
| `POST` | `/campaigns/targeting/availability` | `campaigns.read` | Check campaign-wide or per-advertisement / per-screen (`screen_position`, `slot_type`) geofence + schedule conflicts |
| `GET` | `/campaigns/:id/locations` | `campaigns.read` | Live vehicle proximity & state for a geofence campaign (`delivery_mode: "geofence"`) |
| `GET` | `/campaigns/fleet-options` | `campaigns.read` | Active fleets, routes, vehicles, `displayLayout` (`outputMapping` `HDMI_1..HDMI_4`), and screens |
| `GET` | `/campaigns/slots/availability` | `campaigns.read` | Check exclusive route/vehicle/screen slot overlaps (`inventory` mode) |
| `GET` | `/campaigns/mqtt-status` | `campaigns.read` | Check MQTT broker connectivity, online edge boxes, and recent playbacks |
| `GET` | `/campaigns/analytics` | `campaigns.analytics` | Aggregate campaign analytics (`ownerType=government`) |
| `GET` | `/campaigns/analytics/overview` | `campaigns.analytics` | Analytics overview alias |
| `GET` | `/campaigns/:id/analytics` | `campaigns.analytics` | Single campaign analytics (agency-scoped) |
| `GET` | `/government/analytics` | `campaigns.analytics` | Government dashboard KPIs, daily playback trend, QR scan breakdown, categories & top campaigns |
| `GET` | `/campaigns/tracking/live` | `tracking.read` | Live vehicle tracking telemetry |
| `GET` | `/campaigns/tracking/routes` | `tracking.read` | Live transit route tracking data |
| `POST` | `/google-apis/demo/places` | Public (no auth) | Place autocomplete helper for picking geofence coordinates |
| `POST` | `/uploads` | Bearer auth | Upload image/media file (field `file`, max **50 MB**) |
| `POST` | `/uploads/video` | Bearer auth | Upload video PSA creative (field `video`, max **500 MB**) |
| `POST` | `/uploads/document` | Bearer auth | Upload sanction/compliance document (field `file`) |
| `GET` / `POST` / `DELETE` | `/reports`, `/reports/:id`, `/reports/generate` | `reports.*` | List, generate, view, and delete compliance reports |
| `GET` / `POST` | `/exports` | `exports.run` | List or request asynchronous compliance exports |
| `GET` / `POST` | `/billing/wallet`, `/billing/invoices*`, `/billing/transactions` | `billing.read` | Agency billing wallet, PSA clearance invoices, HTML view, invoice pay, and transactions |
| `GET` | `/dashboard/admin/kpis`, `/dashboard/live-summary` | `dashboard.kpis` | Portal KPI & live summary endpoints |

---

## 4. Geofence campaigns & multi-screen independent advertisements

A geofence campaign plays on compatible buses only while fresh GPS data places the bus inside at least one selected circle and within the active broadcast schedule window.

### 4.1 Geofence object & rules

```json
{
  "label": "Vijay Nagar, Indore",
  "address": "Vijay Nagar, Indore, Madhya Pradesh",
  "latitude": 22.7533,
  "longitude": 75.8937,
  "radius_m": 10000
}
```

- `delivery_mode: "geofence"` requires at least one geofence.
- `latitude`: `-90` to `90`; `longitude`: `-180` to `180`; `radius_m`: `100` to `50000` metres (convert UI km to metres).
- `label` is optional (max `200` chars); `address` is optional (max `500` chars).
- Overlapping circles inside the **same** campaign/ad unit combine into one eligible area and do not double-play.
- Targeting mode cannot be changed between `inventory` and `geofence` after creation (`409`).
- **Media types in geofence mode:** Accepts `"image"`, `"video"`, `"pdf"`, **OR `"url"` strictly for HTTPS YouTube video URLs** (`youtube.com`, `www.youtube.com`, `m.youtube.com`, `youtu.be`). Non-HTTPS or non-YouTube URLs fail (`Use an image, video, PDF or HTTPS YouTube video URL.`). Note that remote `"url"` items play on-device but do not qualify as metered verified Proof-of-Play impressions (`verifiableMedia: false`).

### 4.2 Preview eligible buses (`POST /api/v1/campaigns/targeting/preview`)

Capability: `campaigns.read`

```json
{
  "delivery_mode": "geofence",
  "geofences": [{
    "label": "Indore",
    "latitude": 22.7196,
    "longitude": 75.8577,
    "radius_m": 10000
  }]
}
```

When editing, also send `"campaign_id": 125` so saved inventory scope is used. Response `data`:

```json
{
  "eligible_devices": 24,
  "supported_devices": 20,
  "inside_vehicles": 7,
  "vehicles": [{
    "vehicle_id": 41,
    "edge_device_id": 18,
    "bus_number": "MP09-AB-1234",
    "supported": true,
    "state": "inside",
    "distance_m": 2450,
    "lat": 22.735,
    "lng": 75.88,
    "recorded_at": "2026-12-15T08:30:00.000Z"
  }],
  "as_of": "2026-12-15T08:30:05.000Z"
}
```

`state` can be `"inside"`, `"outside"`, or `"gps_unavailable"`. Preview reflects current GPS fixes; buses entering later join automatically during the live window.

### 4.3 Check location, screen & schedule availability (`POST /api/v1/campaigns/targeting/availability`)

Capability: `campaigns.read`

1. **Per-Advertisement / Per-Screen Check (Multi-Screen Mode):** Include `screen_position` (`"front" | "left" | "right" | "rear"`) and/or `screen_positions[]`, `schedule_type` (`"slot" | "shift"`), `operational_shift` (if `"shift"`), `slot_type` (`"shared" | "exclusive"`), date/time/day filters, and optional `campaign_id`:

```json
{
  "campaign_id": 125,
  "client_reference": "psa-front",
  "screen_position": "front",
  "slot_type": "shared",
  "schedule_type": "shift",
  "operational_shift": "morning",
  "start_date": "2026-12-20",
  "end_date": "2026-12-31",
  "broadcast_start_time": "06:00",
  "broadcast_end_time": "14:00",
  "active_days": ["Mon", "Tue", "Wed", "Thu", "Fri"],
  "geofences": [{
    "label": "Indore Central",
    "latitude": 22.7196,
    "longitude": 75.8577,
    "radius_m": 10000
  }]
}
```

Response `data`:

```json
{
  "client_reference": "psa-front",
  "conflict": false,
  "conflicts": [],
  "message": "Screen, area and schedule are available."
}
```

If conflicting (`conflict: true`), `conflicts[]` returns `[{ client_reference, campaign_id, campaign_code, campaign_title, advertisement_id, screen_position }]`.

2. **Campaign-Level Check (without `screen_position`/`screen_positions`):** Returns `{ "conflict": false, "message": "Area and schedule are available." }` or `{ "conflict": true, "message": "Broadcast area and schedule conflict with campaign CMP-XXXX..." }`.

**Shared vs. Exclusive Conflict Semantics:**

- `slot_type` / `slotType` must be `"shared"` (default on create) or `"exclusive"`.
- Shared ads (`"shared"`) rotate together without blocking other `"shared"` ads.
- Conflicts occur whenever **either** the incoming OR existing active/holding booking is `"exclusive"` (legacy campaigns without `advertisement_configurations` are treated conservatively as `"exclusive"`) and they overlap on:
  - organization `inventory_scope`,
  - target screen position(s) (`front`, `left`, `right`, `rear`),
  - service dates, active weekdays, and IST clock windows (including overnight shifts across midnight), AND
  - intersecting geo-fence circles (center distance `<=` sum of radii).
- Availability checks are advisory previews; conflicts are enforced transactionally on non-draft create/update, `/submit`, and `/approve` (`409`). Government campaigns do **not** automatically override existing exclusive commercial bookings (use `/emergency-broadcasts` for mandatory public-safety preemption).

### 4.4 Create government geofence campaign with optional multi-screen ads (`POST /api/v1/campaigns`)

Government campaigns accept single-feed geofences **or** up to `50` independent screen configurations via `advertisement_configurations` (alias `advertisements`), with `media[]` linked by `client_reference` and `screen_position`:

```json
{
  "owner_type": "government",
  "government_agency_id": 12,
  "type": "government_psa",
  "title": "Road Safety & Transit Advisory",
  "description": "Multi-screen public road safety PSA across Indore.",
  "delivery_mode": "geofence",
  "slot_type": "shared",
  "geofences": [
    {
      "label": "Indore Central",
      "latitude": 22.7196,
      "longitude": 75.8577,
      "radius_m": 10000
    }
  ],
  "start_date": "2026-12-20",
  "end_date": "2026-12-31",
  "broadcast_start_time": "06:00",
  "broadcast_end_time": "22:00",
  "active_days": ["Mon", "Tue", "Wed", "Thu", "Fri"],
  "duration_per_play_sec": 15,
  "priority": "normal",
  "status": "draft",
  "advertisement_configurations": [
    {
      "client_reference": "psa-front",
      "name": "Front Helmet Advisory",
      "sequence_order": 1,
      "screen_position": "front",
      "screen_positions": ["front"],
      "geofences": [
        {
          "label": "Indore Central",
          "latitude": 22.7196,
          "longitude": 75.8577,
          "radius_m": 10000
        }
      ],
      "schedule_type": "shift",
      "operational_shift": "morning",
      "starts_on": "2026-12-20",
      "ends_on": "2026-12-31",
      "active_days": ["Mon", "Tue", "Wed", "Thu", "Fri"],
      "broadcast_start_time": "06:00",
      "broadcast_end_time": "14:00",
      "display_duration_sec": 15,
      "priority": "high",
      "rotation_weight": 3,
      "fallback_behavior": "pause",
      "is_enabled": true
    }
  ],
  "media": [
    {
      "client_reference": "psa-front",
      "screen_position": "front",
      "file_url": "https://cdn.example.com/road-safety.mp4",
      "media_type": "video",
      "duration_sec": 15,
      "display_duration_sec": 15,
      "sequence_order": 1,
      "is_enabled": true
    }
  ]
}
```

**Additional Rules:**

- **Screen Positions & HDMI Routing:** Supported logical positions are `"front"`, `"left"`, `"right"`, `"rear"` (mapped per bus to `HDMI_1..HDMI_4` in `GET /campaigns/fleet-options` `displayLayout.outputMapping`). Independent-screen campaigns fail closed if zero target vehicles match (no untargeted broad fallback).
- **Operational Shifts:** When `schedule_type: "shift"`, backend canonicalizes `morning`/`morning_peak` (`06:00–14:00`), `evening`/`evening_peak` (`14:00–22:00`), `night`/`night_shuttle` (`22:00–06:00`, overnight `ends_next_day: true`), `full_transit`/`regular_day` (`05:00–23:30`), and `all_day` (`00:00–23:59`). `ends_next_day` is always derived server-side from `endTime <= startTime`.
- **Per-Ad Sequencing & Rotation:** `media[].sequence_order` uniqueness is scoped per `client_reference`. Each advertisement configures `priority` (`"low" | "normal" | "high"`), `rotation_weight` (`1..10`), `fallback_behavior` (`"pause" | "rotation" | "default"`), and `display_duration_sec` (`1..300`).
- **Schedules & IST Validation:** Legacy single-schedule geofence flights require `start_date <= end_date` (max `365` days) and `broadcast_start_time < broadcast_end_time`. Non-draft submissions validate dates against **IST (`+05:30`)**. Active days use `Sun`, `Mon`, `Tue`, `Wed`, `Thu`, `Fri`, `Sat`.
- **Targets & Overrides:** Omit `targets` in `geofence` mode (derived from authorized active org scope). Emergency preemption must use `/emergency-broadcasts`.

### 4.5 Update campaign (`PATCH / PUT /api/v1/campaigns/:id`)

Send only changed fields (`priority` accepts `"low" | "normal" | "high"`). If `geofences` or `advertisement_configurations` is sent, send the complete desired array. Live and completed campaigns return `409 CONFLICT`.

- Sending `advertisement_configurations` without `media` automatically re-links existing `CampaignMedia` rows by `client_reference`.
- Sending `media` without `advertisement_configurations` preserves existing ad configurations and re-links new media rows by `client_reference`.

```json
{
  "geofences": [{
    "label": "Indore Updated Area",
    "latitude": 22.7196,
    "longitude": 75.8577,
    "radius_m": 12000
  }],
  "broadcast_start_time": "10:00",
  "broadcast_end_time": "17:00"
}
```

---

## 5. Inventory slot availability

`GET /api/v1/campaigns/slots/availability` checks exclusive (`slotType: "exclusive"`) route/vehicle/screen booking windows (`inventory` mode; `slotType: "shared"` does not lock exclusive slots and `draft` campaigns do not hold reservations). `startDate..endDate` overlaps are inclusive and inspect actual matching `activeDays` inside the overlapping date range. For geo-fenced campaigns, always use `POST /api/v1/campaigns/targeting/availability`.

---

## 6. Emergency broadcast APIs

Emergency broadcasts are separate from regular PSA campaigns. After Super Admin approval, they preempt commercial/PSA playback across **all enabled HDMI outputs** (`emergencyMode: "all_enabled_outputs"`) until revoked or auto-expired.

| Method | Endpoint | Guard / Capability | Purpose |
|---|---|---|---|
| `GET` | `/emergency-broadcasts` | `emergency.read` | List emergency broadcasts |
| `POST` | `/emergency-broadcasts/targeting/preview` | `emergency.create` | Preview authorized buses & current GPS inside emergency geofences (`{ authorizedDevices, inside, outside, gpsUnavailable, devices[] }`) |
| `GET` | `/emergency-broadcasts/:id` | `emergency.read` | Emergency detail, geofences, media & delivery telemetry |
| `POST` | `/emergency-broadcasts` | `emergency.create` | Submit new emergency request (`status: "pending_approval"`) |
| `PATCH` / `PUT` | `/emergency-broadcasts/:id` | `emergency.update` | Update pending/eligible emergency (`unknown(false)` strict schema) |
| `POST` | `/emergency-broadcasts/:id/revoke` | `emergency.revoke` | Revoke active override & restore scheduled playlists |
| `DELETE` | `/emergency-broadcasts/:id` | `emergency.delete` | Delete eligible broadcast |
| `POST` | `/emergency-broadcasts/:id/approve` | **Super Admin-only** | Approve & dispatch `EMERGENCY_OVERRIDE` via MQTT |
| `POST` | `/emergency-broadcasts/:id/reject` | **Super Admin-only** | Reject pending emergency (`{ reason }`) |

**Emergency Request Schema & Rules (`POST / PUT / PATCH /emergency-broadcasts`):**

- Strict payload validation (`unknown(false)`):
  - **Targeting:** `targetScope` (`"all"` | `"geofence"`, required on create). Legacy route/vehicle fields (`targets`, `target_routes`, `routeId`, `vehicleIds`) are rejected (`422` / `400`). For `"geofence"`, supply `geofences[]` (`1..50` items with integer `radius_m` `100..50000`).
  - **Content & Controls:** `title` / `headline`, `message` / `bodyText` / `body_text` (at least one of text/title fields required on create), `authority`, `issuedBy` / `issued_by`, `governmentAgencyId`, `severity`, `targetArea`, `tickerText` (cleared to `null` if identical to message), `emergencyNumber` (max `40`), `sirenSound`, `audioChime` / `audio_chime_enabled`, `pushNotification`, `allVehicles`, `allDisplays`, `autoExpireMinutes` (`1..1440`) / `auto_expire`.
  - **Media (`media[]` max `100`):** Each item requires `{ mediaUrl (http/https URI), mediaType ("image"|"video"|"pdf"|"url"), displayDurationSec (1..300), name? }`. **Important:** When `targetScope === "geofence"`, only downloadable `"image"`, `"video"`, or `"pdf"` media are permitted (YouTube/streaming links are rejected on geofenced emergencies).
- **Single-Active & Expiry Behavior:** Only one active emergency override can run platform-wide at a time (`409` on approve if another is active). `autoExpireMinutes` countdown begins when **approved**, not at submission; upon expiry or `/revoke`, edge devices restore scheduled campaign loops automatically.

---

## 7. Government agency APIs

| Method | Endpoint | Access | Purpose |
|---|---|---|---|
| `GET` | `/government/meta/options` | Authenticated | Combined department categories, jurisdictions & clearance levels |
| `GET` | `/government/department-categories` | Authenticated | Department category options |
| `GET` | `/government/jurisdictions` | Authenticated | Jurisdiction options |
| `GET` | `/government/clearance-levels` | Authenticated | Clearance level options |
| `GET` | `/government` | `campaigns.read` | List visible agencies (search, status, pagination, `meta.stats`) |
| `GET` | `/government/:id` | `campaigns.read` | Agency profile, broadcasts, campaigns & documents |
| `GET` | `/government/analytics` | `campaigns.analytics` | Government analytics dashboard metrics |

Agency `POST`, `PATCH`, `PUT`, `PATCH /:id/status`, and `DELETE` routes are **Super Admin-only**.

---

## 8. Recommended app integration flow

1. Authenticate as `ROLE-GOVT-AGENCY` and load `/government/meta/options` + `GET /campaigns/fleet-options` (for screen HDMI layout capability).
2. Select `inventory` or `geofence` before campaign creation (`delivery_mode` cannot change later).
3. For geofence / multi-screen PSAs, configure geo-fences (converting UI km to `radius_m`) and optional `advertisement_configurations[]` (`front`, `left`, `right`, `rear`, shifts/slots, `slot_type: "shared" | "exclusive"`).
4. Call `POST /campaigns/targeting/preview` to inspect covered vehicles and `POST /campaigns/targeting/availability` per screen configuration (or campaign-wide).
5. If `data.conflict` is true, adjust screen, area, or schedule window.
6. Upload media via `POST /uploads` / `POST /uploads/video` and create as `draft` with `owner_type: "government"` and `type: "government_psa"` (set `budget: 0` for free PSA sanction clearance).
7. Submit using `POST /campaigns/:id/submit` (`pending_approval`) until Super Admin approves/rejects.
8. Once approved & cleared (`payment_status: "paid"`), monitor/control playback via `GET /campaigns/:id`, `/campaigns/:id/locations`, `/campaigns/:id/start`, `/stop`, `/end`, `/government/analytics`, `/reports`, and `/billing/invoices`.
9. For immediate public safety preemption across buses, use `/emergency-broadcasts/targeting/preview` + `POST /emergency-broadcasts` (and `/revoke` once resolved).

```text
draft -> pending_approval -> approved (paid/cleared) -> live ◀──(/start)──▶ paused
                          \-> rejected                    \────(/end)────▶ completed
```

Clearance (`budget <= 0` vs. paid PSA) and IST auto-scheduling (`advertisementWindow` / `playbackWindow`) drive transitions automatically. Always render the API-returned `status`, `payment_status`, and `schedule_status`; do not calculate them locally.

---

## 9. Related docs

- [App Developer Guide](../APP_DEVELOPER_GUIDE.md)
- [Complete API Reference](../API_REFERENCE.md)
- [Realtime & GPS Contract](../REALTIME_AND_GPS.md)
- [Commercial Advertiser Guide](advertiser.md)
- [Common Services](common-services.md)
