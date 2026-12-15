# Commercial Advertiser Portal API Integration Guide

> **Audience:** Commercial Advertiser mobile/web app developers
>
> **Role:** `ROLE-ADVERTISER`
>
> **Base URL:** `https://api.vmovexa.com/api/v1`
>
> **Local URL:** `http://localhost:4000/api/v1`
>
> **Authentication:** `Authorization: Bearer <access_token>` (send `X-Client-Type: app` on login/refresh/session operations)
>
> **Updated:** 2026-12-15
>
> **Source:** Current backend routes, Joi validation schemas, campaign/advertisement/slot/geofence/review/fleet services, and permission registry

This guide contains **Commercial Advertiser Portal** integration details (plus public checkout and QR landing flows triggered by advertiser campaigns). **Super Admin-only** and non-advertiser routes are explicitly marked and must not be exposed as advertiser actions.

For shared conventions, authentication/OTP/refresh tokens, and realtime Socket.IO/MQTT details, see [App Developer Guide](../APP_DEVELOPER_GUIDE.md), [Complete API Reference](../API_REFERENCE.md), [Realtime & GPS Contract](../REALTIME_AND_GPS.md), [Common Services](common-services.md), and [Finance APIs](finance.md).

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

Paginated list endpoints default to `page=1`, `limit=20` (max `limit=100`). Note that `GET /campaigns` returns `{ rows, meta: { page, limit, total, totalPages } }` wrapped inside the controller success envelope.

Error responses use `code` (never `error`):

```json
{
  "success": false,
  "code": "VALIDATION_FAILED",
  "message": "Validation failed.",
  "errors": [{ "in": "body", "field": "title", "message": "\"title\" is required" }],
  "meta": { "requestId": "<request correlation id>" }
}
```

| HTTP status | Meaning |
|---|---|
| `400` | Invalid state transition or business rule rejection |
| `401` | Missing/expired token or invalid OTP |
| `402` | Subscription/payment required |
| `403` | Missing capability, tenant mismatch, or campaign ownership violation |
| `404` | Record unavailable in the current advertiser/tenant scope |
| `409` | Route/vehicle/screen slot conflict, geofence booking conflict, or locked campaign status |
| `422` | Joi request validation failure (`errors[].field`) |

**Tenancy & Advertiser Ownership:**

- **VMOVEXA Business Roles:** The `ROLE-ADVERTISER` user is an internal VMOVEXA Campaign Manager creating/managing DOOH transit campaigns on behalf of an external Brand / Client Customer (`clientName`, `clientCompany`, `clientPhone`, `clientEmail`, etc.).
- Tenant scope and `Advertiser` linkage derive from the authenticated JWT (`Advertiser.user_id === req.user.id`). On `POST /campaigns`, if no `Advertiser` row exists for the signed-in advertiser user yet, the backend auto-provisions one.
- Advertisers can only read, edit, delete (`draft` only), pay, control, review, and view analytics for **their own campaigns**. Accessing another advertiser's campaign returns `403`.

---

## 2. Advertiser permissions & access boundaries

| Backend capability | Advertiser permission (`ROLE-ADVERTISER`) |
|---|---|
| `campaigns.read` | `advertiser.campaigns.view` |
| `campaigns.create` | `advertiser.campaigns.create` |
| `campaigns.update` | `advertiser.campaigns.update` |
| `campaigns.delete` | `advertiser.campaigns.delete` |
| `campaigns.submit` | `advertiser.campaigns.submit` |
| `campaigns.run` | `advertiser.campaigns.run` |
| `campaigns.pay` | `advertiser.campaigns.pay` |
| `campaigns.analytics` | `advertiser.analytics.view` |
| `reports.read` / `reports.create` / `reports.delete` / `exports.run` | `advertiser.reports.view` / `advertiser.reports.export` |
| `billing.read` | `advertiser.billing.view` |
| `dashboard.kpis` | `advertiser.dashboard.view` |

**Important Restrictions (Do Not Expose in Advertiser UI):**

1. **Super Admin-only Campaign Approval & Moderation:**
   - `POST /campaigns/:id/approve`, `POST /campaigns/:id/reject`, `POST /campaigns/:id/verify` (`requireSuperAdmin`)
   - `GET /campaigns/reviews/all`, `PATCH /campaigns/reviews/:reviewId/status` (`requireSuperAdmin`)
2. **Super Admin-only Advertiser Directory Mutations:**
   - `POST /advertisers`, `PATCH /advertisers/:id`, `PUT /advertisers/:id`, `PATCH /advertisers/:id/status`, `DELETE /advertisers/:id` (`requireSuperAdmin`)
3. **Fleet / Govt Live Tracking Routes (`tracking.read`):**
   - `GET /campaigns/tracking/live` and `GET /campaigns/tracking/routes` require `tracking.read` (`fleet.tracking.view` / `government.tracking.view`), which is **not** assigned to `ROLE-ADVERTISER`.
   - For **Geofence** campaigns, use `GET /campaigns/:id/locations` (`campaigns.read`) to view campaign-scoped vehicle proximity & delivery state.

---

## 3. Campaign & advertiser APIs

All authenticated paths below are prefixed with `/api/v1`.

### 3.1 Campaign CRUD & lifecycle controls

| Method | Endpoint | Guard / Capability | Purpose |
|---|---|---|---|
| `GET` | `/campaigns` | `campaigns.read` | List advertiser's campaigns with filters & pagination |
| `GET` | `/campaigns/:id` | `campaigns.read` | Fetch single campaign by numeric `id` or `code` (including `CMP-...`) |
| `POST` | `/campaigns` | `campaigns.create` | Create draft or submit commercial campaign (`inventory` or `geofence`) |
| `PATCH` / `PUT` | `/campaigns/:id` | `campaigns.update` | Update non-live/non-completed campaign (`409` if `live` or `completed`) |
| `DELETE` | `/campaigns/:id` | `campaigns.delete` | Delete a **`draft`** campaign (`403` for non-draft as Advertiser) |
| `POST` | `/campaigns/:id/submit` | `campaigns.submit` | Submit `draft` or `rejected` campaign for Super Admin approval |
| `POST` | `/campaigns/:id/start` | `campaigns.run` | Start/resume eligible paid campaign (inventory or geofence) |
| `POST` | `/campaigns/:id/stop` | `campaigns.run` | Manually pause/stop broadcast (`status: "paused"`) |
| `POST` | `/campaigns/:id/pause` | `campaigns.run` | Alias of `/stop` |
| `POST` | `/campaigns/:id/end` | `campaigns.run` | Permanently end campaign, release slots & stop devices (`status: "completed"`) |
| `POST` | `/campaigns/:id/complete` | `campaigns.run` | Alias of `/end` |
| `POST` | `/campaigns/:id/approve` | **Super Admin-only** | Approve & trigger clearance/payment link flow |
| `POST` | `/campaigns/:id/reject` | **Super Admin-only** | Reject campaign with reason & release slots |
| `POST` | `/campaigns/:id/verify` | **Super Admin-only** | Verify & approve campaign (`verifyCampaign`) |

### 3.2 Targeting, geofencing, inventory & MQTT

| Method | Endpoint | Guard / Capability | Purpose |
|---|---|---|---|
| `POST` | `/campaigns/targeting/preview` | `campaigns.read` | Preview eligible devices & live vehicle positions inside geofences |
| `POST` | `/campaigns/targeting/availability` | `campaigns.read` | Check campaign-wide or per-advertisement / per-screen (`screen_position`, `slot_type`) geofence + schedule overlap before create/edit |
| `GET` | `/campaigns/:id/locations` | `campaigns.read` | Live vehicle proximity/state for a geofence campaign (`delivery_mode: "geofence"`) |
| `GET` | `/campaigns/fleet-options` | `campaigns.read` | Active fleets, routes, assigned vehicles, display layouts (`outputMapping`, `HDMI_1..HDMI_4`), and registered display screens |
| `GET` | `/campaigns/slots/availability` | `campaigns.read` | Check exclusive booked windows & date/weekday/time overlaps on a route (`inventory` mode) |
| `GET` | `/campaigns/mqtt-status` | `campaigns.read` | Check MQTT broker connectivity, online edge boxes, and recent playbacks |
| `POST` | `/google-apis/demo/places` | Public (no auth) | Place autocomplete search helper when picking geofence coordinates |

### 3.3 Payments & unauthenticated customer checkout

| Method | Endpoint | Guard / Capability | Purpose |
|---|---|---|---|
| `POST` | `/campaigns/:id/share-payment-link` | `campaigns.update` | Queue customer checkout URL via Email / SMS / WhatsApp |
| `POST` | `/campaigns/:id/pay` | `campaigns.pay` | Initiate authenticated Razorpay payment order for approved unpaid campaign |
| `POST` | `/campaigns/:id/pay/confirm` | `campaigns.pay` | Verify & confirm gateway payment (creates `Payment`, `Invoice`, `GstRecord`, QR) |
| `POST` | `/campaigns/:id/confirm-payment` | `campaigns.pay` | Alias of `/pay/confirm` |
| `POST` | `/campaigns/:id/record-offline-payment` | `campaigns.pay` | Record cash / cheque / DD / NEFT / RTGS / IMPS / UPI manual settlement |
| `GET` | `/campaigns/:id/public-checkout` | **Public** (`?token=`) | Unauthenticated checkout summary, GST breakdown & active gateways |
| `GET` | `/campaigns/:id/public-invoice` | **Public** (`?token=`) | Unauthenticated HTML GST invoice (`?autoPrint=1` optional) |
| `POST` | `/campaigns/:id/public-order` | **Public** (`body.token`) | Unauthenticated gateway order creation for checkout page |
| `POST` | `/campaigns/:id/public-pay` | **Public** (`body.token`) | Unauthenticated gateway signature verification & payment confirmation |

### 3.4 Analytics, QR reviews & supporting endpoints

| Method | Endpoint | Guard / Capability | Purpose |
|---|---|---|---|
| `GET` | `/campaigns/analytics` | `campaigns.analytics` | Aggregate KPIs, daily chart series, campaigns & review summary |
| `GET` | `/campaigns/analytics/overview` | `campaigns.analytics` | Alias of `/campaigns/analytics` |
| `GET` | `/campaigns/:id/analytics` | `campaigns.analytics` | Single campaign analytics (owner-scoped) |
| `GET` | `/campaigns/:id/reviews` | `campaigns.read` | Commuter ratings & comments for a specific campaign (owner-scoped) |
| `GET` | `/campaigns/reviews/all` | **Super Admin-only** | Platform-wide review moderation list |
| `PATCH` | `/campaigns/reviews/:reviewId/status` | **Super Admin-only** | Update review status (`new` / `reviewed`) |
| `GET` | `/qr/:code` | **Public** (rate-limited) | Track scan & redirect `302` to web landing page (`?json=true` returns JSON) |
| `GET` | `/qr/scan/:code` | **Public** (rate-limited) | Alias of `/qr/:code` |
| `GET` | `/qr/scan/:code/landing` | **Public** (rate-limited) | Load landing info, `redirectUrl`, `scanToken`, and `qrScanId` |
| `POST` | `/qr/:code/review` | **Public** (rate-limited) | Submit commuter ratings (`1..5`) using `scanToken` |
| `GET` | `/advertisers` | `campaigns.read` | List advertiser directory (`search`, `status` with `deactivated`/`inactive` aliases, `sortBy`, pagination) |
| `GET` | `/advertisers/:id` | `campaigns.read` | View advertiser record details (`/campaigns/advertisers/:id` alias) |
| `POST` | `/uploads` | Bearer auth | Upload image/media file (field `file`, max **50 MB**) |
| `POST` | `/uploads/video` | Bearer auth | Upload video ad creative (field `video`, max **500 MB**) |
| `POST` | `/uploads/document` | Bearer auth | Upload compliance / offline payment proof document (field `file`) |
| `GET` / `POST` / `DELETE` | `/reports`, `/reports/:id`, `/reports/generate` | `reports.*` | List, generate, view, and delete campaign/analytics reports |
| `GET` / `POST` | `/exports` | `exports.run` | List or request asynchronous report/data exports |
| `GET` / `POST` | `/billing/wallet`, `/billing/invoices*`, `/billing/transactions`, `/billing/subscription` | `billing.read` | Advertiser wallet, invoices, HTML invoice view, invoice pay & transactions |
| `GET` | `/dashboard/admin/kpis`, `/dashboard/live-summary` | `dashboard.kpis` | Dashboard KPI summary |

---

## 4. Detailed endpoint contracts

### 4.1 List campaigns (`GET /api/v1/campaigns`)

Query parameters:

- `page` (default `1`), `limit` (default `20`, max `100`)
- `status`: `draft`, `pending_approval`, `approved`, `live`, `paused`, `rejected`, `completed` (`active` aliases `live`; `scheduled` aliases `approved`)
- `paymentStatus` or `payment_status`: `unpaid`, `pending`, `paid`, `refunded`
- `ownerType` or `owner_type`: pass `advertiser` (or `commercial`) to exclude government PSAs
- `type`: `commercial_ad` | `government_psa`
- `autoScheduled` or `auto_schedule_enabled`: `true` / `1`
- `dateFrom`, `dateTo`: `YYYY-MM-DD` date window overlap filter
- `routeId`, `fleetId`, `organizationId` (filter via targeted routes/fleets)
- `search`: searches `title`, `code`, `brand_name`, `category`, `client_name`, `client_company`, `client_phone`, `client_email`

When authenticated as `ROLE-ADVERTISER`, results are automatically filtered to the caller's linked `advertiser_id`. Both `GET /campaigns` and `GET /campaigns/:id` also expose `advertisements` and formatted `advertisement_configurations` (sorted by `sequence_order`, with nested `media[]` and primary `creative`) alongside `delivery_summary` for geofence campaigns.

**Advertiser Directory (`GET /api/v1/advertisers`):**

- Query parameters: `page`, `limit`, `search`, `status` (`deactivated` and `inactive` map to `suspended`), and `sortBy` (`newest` default, `oldest`, `name_asc`, `name_desc`).
- Response includes `avatar_url`/`logo_url` on each record and `meta.stats` (`total`, `active`, `suspended`, `verified`).

### 4.2 Upload creative media before campaign submit (`POST /uploads`, `POST /uploads/video`)

Per VMOVEXA workflow, keep local previews on device while editing form steps and upload files right before calling `POST /campaigns` (or `PUT/PATCH /campaigns/:id`).

- `POST /api/v1/uploads` (`multipart/form-data`, field name `file`, max **50 MB**): general creative files / images.
- `POST /api/v1/uploads/video` (`multipart/form-data`, field name `video`, max **500 MB**): `mp4`, `webm`, `ogg`, `mov`, `avi`, `mkv`.
- `POST /api/v1/uploads/document` (`multipart/form-data`, field name `file`, optional `entityType`, `entityId`, `purpose`): offline payment proof / KYC docs.

Omit manual `Content-Type: application/json` so the HTTP client sets the multipart boundary automatically.

### 4.3 Create or update a campaign (`POST /campaigns`, `PATCH /campaigns/:id`)

`POST /campaigns` accepts two targeting modes controlled by `delivery_mode` (`"inventory"` default vs `"geofence"`):

#### Option A: Inventory mode (`delivery_mode: "inventory"`)

Use `GET /campaigns/fleet-options` and `GET /campaigns/slots/availability` first so routes, vehicles, screens, and time windows are valid and conflict-free.

```json
{
  "title": "Summer Hydration Transit Ad",
  "brandName": "AquaPure Beverages",
  "campaignType": "video",
  "category": "FMCG",
  "objective": "Brand Awareness",
  "description": "High-frequency commuter video ad across Tier-1 city routes",
  "targetAudience": "Daily Metro & Bus Commuters",
  "placement": "Rear Screen",
  "priority": "normal",
  "delivery_mode": "inventory",
  "slotType": "shared",
  "timezone": "GMT +05:30 India Standard Time",
  "startDate": "2026-12-05",
  "endDate": "2026-12-20",
  "broadcastStartTime": "08:00:00",
  "broadcastEndTime": "22:00:00",
  "activeDays": ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
  "durationPerPlaySec": 15,
  "budget": 45000,
  "dailyBudget": 3000,
  "promoCode": "WINTER10",
  "qrRedirectUrl": "https://example.com/aquapure-offer",
  "clientName": "Rohan Sharma",
  "clientCompany": "Sharma Beverages Pvt Ltd",
  "clientEmail": "rohan@sharmabev.example",
  "clientPhone": "+919876543210",
  "clientCity": "Pune",
  "clientState": "Maharashtra",
  "clientPincode": "411001",
  "clientAddress": "MG Road, Camp, Pune",
  "targets": [
    {
      "fleetId": 2,
      "fleetName": "PMPML Metro Feeder",
      "routeId": 10,
      "vehicleIds": [101, 102],
      "screenIds": [501, 502]
    }
  ],
  "media": [
    {
      "file_url": "/uploads/videos/1796020841299-sample-5s.mp4",
      "media_type": "video",
      "sequence_order": 1,
      "display_duration_sec": 15,
      "is_enabled": true,
      "resolution": "1920 x 1080"
    },
    {
      "file_url": "/uploads/campaigns/banner.jpg",
      "media_type": "image",
      "sequence_order": 2,
      "display_duration_sec": 10,
      "is_enabled": true,
      "resolution": "1920 x 1080"
    }
  ],
  "status": "pending_approval"
}
```

#### Option B: Geofence mode (`delivery_mode: "geofence"`)

In `geofence` mode, delivery is triggered dynamically when GPS-tracked vehicles enter any configured circular geofence. Send `geofences` (1 to N circles; `targets` are omitted/ignored in `geofence` mode):

```json
{
  "title": "Hinjewadi IT Park Lunch Promo",
  "brandName": "FreshBox",
  "delivery_mode": "geofence",
  "geofences": [
    {
      "label": "Hinjewadi Phase 1 Circle",
      "address": "Hinjewadi Phase 1, Pune",
      "latitude": 18.5912716,
      "longitude": 73.738909,
      "radius_m": 2000
    }
  ],
  "startDate": "2026-12-05",
  "endDate": "2026-12-15",
  "broadcastStartTime": "11:00:00",
  "broadcastEndTime": "16:00:00",
  "activeDays": ["Mon", "Tue", "Wed", "Thu", "Fri"],
  "budget": 25000,
  "clientName": "Anita Verma",
  "clientPhone": "+919822001122",
  "clientEmail": "anita@freshbox.example",
  "media": [
    {
      "file_url": "/uploads/campaigns/lunch-promo.jpg",
      "media_type": "image",
      "sequence_order": 1,
      "display_duration_sec": 15,
      "is_enabled": true
    }
  ],
  "isDraft": false
}
```

#### Option C: Multi-Screen Independent Advertisements (`advertisement_configurations` / `advertisements`)

For `geofence` campaigns targeting different vehicle screens (`"front"`, `"left"`, `"right"`, `"rear"`) with separate playlists, geo-fences, schedules/shifts, priorities, or fallback rules, send `advertisement_configurations` (alias `advertisements`, `1..50` items) and link each uploaded `media[]` item via `client_reference` + `screen_position`:

```json
{
  "title": "Metro Hub Multi-Screen Campaign",
  "brandName": "FreshBox",
  "delivery_mode": "geofence",
  "slotType": "shared",
  "geofences": [
    {
      "label": "Airport Gate",
      "address": "IGI T3, New Delhi",
      "latitude": 28.5562,
      "longitude": 77.1,
      "radius_m": 2500
    }
  ],
  "startDate": "2026-12-20",
  "endDate": "2026-12-31",
  "broadcastStartTime": "06:00",
  "broadcastEndTime": "22:00",
  "activeDays": ["Mon", "Tue", "Wed", "Thu", "Fri"],
  "budget": 32000,
  "clientName": "Anita Verma",
  "clientPhone": "+919822001122",
  "clientEmail": "anita@freshbox.example",
  "advertisement_configurations": [
    {
      "client_reference": "ad-front",
      "media_client_reference": "ad-front",
      "name": "Front Airport Offer",
      "sequence_order": 1,
      "screen_position": "front",
      "screen_positions": ["front"],
      "geofences": [
        {
          "label": "Airport Gate",
          "latitude": 28.5562,
          "longitude": 77.1,
          "radius_m": 2500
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
    },
    {
      "client_reference": "ad-rear-night",
      "name": "Rear Night Shuttle Offer",
      "sequence_order": 2,
      "screen_positions": ["rear", "left"],
      "geofences": [
        {
          "label": "Connaught Place",
          "latitude": 28.6315,
          "longitude": 77.2167,
          "radius_m": 2000
        }
      ],
      "schedule_type": "shift",
      "operational_shift": "night",
      "starts_on": "2026-12-20",
      "ends_on": "2026-12-31",
      "active_days": ["Fri", "Sat"],
      "broadcast_start_time": "22:00",
      "broadcast_end_time": "06:00",
      "display_duration_sec": 20,
      "priority": "normal",
      "rotation_weight": 2,
      "fallback_behavior": "default",
      "is_enabled": true
    }
  ],
  "media": [
    {
      "client_reference": "ad-front",
      "screen_position": "front",
      "file_url": "/uploads/campaigns/front-airport.jpg",
      "media_type": "image",
      "sequence_order": 1,
      "display_duration_sec": 15,
      "is_enabled": true
    },
    {
      "client_reference": "ad-rear-night",
      "screen_position": "rear",
      "file_url": "/uploads/videos/rear-night.mp4",
      "media_type": "video",
      "sequence_order": 1,
      "display_duration_sec": 20,
      "is_enabled": true
    }
  ],
  "status": "pending_approval"
}
```

**Advertisement Configuration Field Reference:**

- `client_reference` / `clientReference` (or `id`, max `80`): Required unique ID within the campaign. `media_client_reference` defaults to `client_reference`.
- `screen_position` / `screenPosition` (`"front" | "left" | "right" | "rear"`) and/or `screen_positions` / `screenPositions` (`1..4` unique values): Logical screen positions on each vehicle (mapped dynamically per bus to `HDMI_1..HDMI_4` via `VehicleDisplayLayout.output_mapping`).
- `schedule_type` / `scheduleMode`: `"slot"` (explicit clock window) or `"shift"` (preset transit shift).
- `operational_shift` / `shift` (required when `schedule_type === "shift"`): Accepted aliases canonicalized by backend:
  - `"morning"` / `"morning_peak"` → `"morning_peak"` (`06:00`–`14:00`)
  - `"evening"` / `"evening_peak"` → `"evening_peak"` (`14:00`–`22:00`)
  - `"night"` / `"night_shuttle"` → `"night_shuttle"` (`22:00`–`06:00`, overnight `ends_next_day: true`)
  - `"full_transit"` / `"regular_day"` → `"regular_day"` (`05:00`–`23:30`)
  - `"all_day"` → `"all_day"` (`00:00`–`23:59`)
- `starts_on`/`start_date`/`startDate`, `ends_on`/`end_date`/`endDate`, `active_days`/`selectedDays`, `broadcast_start_time`/`slotStart`, `broadcast_end_time`/`slotEnd`: `ends_next_day` is computed on the server from `endTime <= startTime` (malformed client `endsNextDay` flags are overridden) and carries overnight playback across midnight onto the next calendar date.
- `priority` (`"low" | "normal" | "high"`), `rotation_weight` / `rotationWeight` (`1..10`), `fallback_behavior` / `fallbackBehavior` (`"pause" | "rotation" | "default"`), `display_duration_sec` / `displayDurationSec` (`1..300`), `is_enabled` / `isEnabled` (`false` skips booking conflicts and dispatch).
- **Partial Updates (`PATCH/PUT /campaigns/:id`):** Sending `advertisement_configurations` without `media` automatically re-links existing media rows by `client_reference`; sending `media` without `advertisement_configurations` preserves existing advertisement configs and links new media rows to their matching `client_reference`.

**Important Payload & Validation Rules:**

1. **Draft vs Submit on Create (IST Validation):** Pass `"status": "draft"` or `"isDraft": true` to save a draft without reserving slots/geofences or rejecting past dates. Direct non-draft submissions validate `startDate`/`endDate` in **IST (`+05:30`)**, reject windows already in the past (`400` if `startDate < todayIst` or an explicit `broadcastStartTime` is more than 60s in the past, or `endDate/endTime <= now`), and queue Super Admin approval + registration SMS to `clientPhone`. Calling `POST /campaigns/:id/submit` on an already `pending_approval` campaign is idempotent and returns `{ campaignId, status: "pending_approval", message: "Campaign is already submitted for approval." }`.
2. **Double-Submission Guard:** Creating two campaigns with the exact same `title` by the same user within **15 seconds** returns the existing campaign instead of creating a duplicate.
3. **Slot Booking Mode (`slotType` / `slot_type`):** Strictly validated as `"shared"` (default on create) or `"exclusive"`.
   - In `inventory` mode, `slotType: "shared"` does **not** create exclusive `CampaignSlot` reservations; `"exclusive"` reserves route/vehicle/screen windows.
   - In `geofence` / independent-screen mode, `"shared"` ads rotate together and only conflict when either the incoming or existing campaign is `"exclusive"` (legacy campaigns without `advertisement_configurations` are treated conservatively as `"exclusive"`).
4. **Media Types, YouTube HTTPS Links & Per-Ad Sequencing:**
   - Campaign-level `priority` supports `"low"`, `"normal"`, `"high"`.
   - `media[].media_type` supports `"video"`, `"image"`, `"html"`, `"pdf"`, `"url"`.
   - In `geofence` mode, `"image"`, `"video"`, `"pdf"` are accepted, plus `"url"` **strictly for HTTPS YouTube links** (`https://youtube.com`, `www.youtube.com`, `m.youtube.com`, `youtu.be`). Non-HTTPS or non-YouTube URLs fail (`Use an image, video, PDF or HTTPS YouTube video URL.`). Remote `"url"` creatives play on-device but are excluded from verified Proof-of-Play billing (`verifiableMedia: false`).
   - `media[].display_duration_sec` must be an integer `1..300`.
   - `media[].sequence_order` must be unique integers `1..N` **scoped per `client_reference`** (so separate ad configurations can each sequence `1, 2, ...`).
5. **Role Ownership Enforcement:** A `ROLE-ADVERTISER` cannot spoof a Government PSA path — backend forces `owner_type = "advertiser"` for `ROLE-ADVERTISER`.
6. **Booking Locks:** Slot reservation (`inventory`) and geofence/advertisement overlap checks (`geofence`) run atomically inside a transaction (`campaign_booking_locks`); any overlap on active/non-draft campaigns returns `409 CONFLICT`.

### 4.4 Geofencing preview, availability & locations

| Parameter / Rule | Value |
|---|---|
| `latitude` | `-90` to `90` |
| `longitude` | `-180` to `180` |
| `radius_m` | `100` to `50000` meters (100 m to 50 km) |
| Allowed booking overlap | Shared ads (`slotType: "shared"`) may rotate together; conflicts occur whenever either booking is `"exclusive"` (including legacy single-ad campaigns) with overlapping organization inventory scope, screen positions, dates/weekdays (`active_days`), IST clock windows (including overnight shifts), and intersecting geofence circles |

**Preview Eligible Vehicles (`POST /api/v1/campaigns/targeting/preview`):**

```json
{
  "geofences": [
    {
      "label": "Hinjewadi Phase 1",
      "address": "Pune, Maharashtra",
      "latitude": 18.5912716,
      "longitude": 73.738909,
      "radius_m": 2000
    }
  ],
  "campaign_id": 42
}
```

Response `data`:

```json
{
  "eligible_devices": 12,
  "supported_devices": 10,
  "inside_vehicles": 2,
  "vehicles": [
    {
      "vehicle_id": 101,
      "edge_device_id": 18,
      "bus_number": "MH-12-AB-1234",
      "supported": true,
      "state": "inside",
      "distance_m": 480,
      "lat": 18.5931,
      "lng": 73.7412,
      "recorded_at": "2026-12-01T08:45:10.000Z"
    }
  ],
  "as_of": "2026-12-01T08:45:30.000Z"
}
```

`vehicles[].state` can be `"inside"`, `"outside"`, or `"gps_unavailable"` (when coordinates are absent/stale; `lat` and `lng` are `null`).

**Check Geofence / Screen-Unit Conflict (`POST /api/v1/campaigns/targeting/availability`):**

1. **Per-Advertisement / Per-Screen Check (Recommended for Multi-Screen):** Include `screen_position` (or `screen_positions[]`), `geofences[]`, `schedule_type` (`"slot"` | `"shift"`), `operational_shift` (if `"shift"`), `slot_type` (`"shared"` | `"exclusive"`), `start_date`, `end_date`, `broadcast_start_time`, `broadcast_end_time`, `active_days`, and optional `campaign_id` when editing:

```json
{
  "campaign_id": 42,
  "client_reference": "ad-front",
  "screen_position": "front",
  "slot_type": "exclusive",
  "schedule_type": "shift",
  "operational_shift": "morning",
  "start_date": "2026-12-20",
  "end_date": "2026-12-31",
  "active_days": ["Mon", "Tue", "Wed", "Thu", "Fri"],
  "broadcast_start_time": "06:00",
  "broadcast_end_time": "14:00",
  "geofences": [
    {
      "label": "Airport Gate",
      "latitude": 28.5562,
      "longitude": 77.1,
      "radius_m": 2500
    }
  ]
}
```

Per-ad response `data`:

```json
{
  "client_reference": "ad-front",
  "conflict": true,
  "conflicts": [
    {
      "client_reference": "ad-front",
      "campaign_id": 19,
      "campaign_code": "CMP-XYZ-1A",
      "campaign_title": "Existing Brand",
      "advertisement_id": 9,
      "screen_position": "front"
    }
  ],
  "message": "Screen, area and schedule conflict with campaign CMP-XYZ-1A."
}
```

2. **Campaign-Level Check (without `screen_position`/`screen_positions`):** Send `geofences` plus schedule window (`start_date`, `end_date`, `broadcast_start_time`, `broadcast_end_time`, `active_days`, optional `campaign_id`):

Available response:

```json
{ "conflict": false, "message": "Area and schedule are available." }
```

Conflicting response:

```json
{ "conflict": true, "message": "..." }
```

**Live Geofence Campaign Locations (`GET /api/v1/campaigns/:id/locations`):**

- If `delivery_mode === "geofence"`, returns the same vehicle coverage & proximity payload (`eligible_devices`, `supported_devices`, `inside_vehicles`, `vehicles`, `as_of`).
- If `delivery_mode !== "geofence"`, returns `{ "vehicles": [] }`.
- Campaign detail responses (`GET /campaigns/:id` and `GET /campaigns`) also include `delivery_summary` (`ready_devices`, `inside_vehicles`, `playing_devices`, `reported_devices`, `dispatched_devices`, `as_of`) for geofence campaigns.
- **Proof-of-Play & Fail-Closed Delivery:** Independent-screen campaigns fail closed when 0 target devices match (no emergency broad fallback to untargeted edge boxes), dispatch HDMI routing (`outputMapping` & per-ad `targetDisplays`), and verify playback ACKs asynchronously via durable `playback_verification_jobs` (verifying both playback grant and `startAuthorization`, incrementing `impressions_delivered` without decrementing/mutating `spent` on zero-budget campaigns).

### 4.5 Fleet options & inventory slot availability

**Fleet Options (`GET /api/v1/campaigns/fleet-options`):**

Returns active fleets nested with `routes[]`, `vehicles[]` (`id`, `busNumber`, `edgeDeviceId`, `displaysCount`, `registeredScreensCount`, `displayLayout`, `screens[]`), and `totalScreens`.

- `displayLayout` exposes `{ front, leftSide, rightSide, rear, emergencyExit, outputMapping, emergencyMode, total }` (`outputMapping` maps `front`/`left`/`right`/`rear` to `HDMI_1..HDMI_4` with `enabled` and `rotationDeg`; `emergencyMode` defaults to `"all_enabled_outputs"`).
- `screens[]` exposes `{ id, code, type, size, resolution, status, logicalPosition, positionIndex, hdmiOutput }`. (`GET /campaigns/:id` `targets[].screens[]` likewise includes `logical_position`, `position_index`, `hdmi_output`.)

**Slot Availability (`GET /api/v1/campaigns/slots/availability`):**

- Applies to **`slotType: "exclusive"`** inventory reservations (`draft` campaigns do not hold slots; `endDate` overlaps are inclusive and evaluate actual matching weekdays `activeDays` inside the overlapping date range).

Query parameters:

- `routeId` (required)
- `startDate` (required, `YYYY-MM-DD`)
- `endDate` (required, `YYYY-MM-DD`, span `1..365` days)
- `startTime`, `endTime` (`HH:mm` or `HH:mm:ss`, optional — required to evaluate boolean `conflict`)
- `vehicleIds` (optional comma-separated IDs, e.g. `101,102`)
- `screenIds` (optional comma-separated IDs)
- `activeDays` (optional comma-separated days, e.g. `Mon,Tue,Wed`)
- `excludeCampaignId` (or `campaignId`, optional when editing an existing campaign)

Response `data`:

```json
{
  "routeId": 10,
  "startDate": "2026-12-05",
  "endDate": "2026-12-20",
  "bookedCount": 1,
  "conflict": false,
  "booked": [
    {
      "campaignId": 19,
      "campaignCode": "CMP-XYZ-1A",
      "campaignTitle": "Existing Brand",
      "vehicleId": 101,
      "screenId": null,
      "bookingScope": "vehicle",
      "activeDays": ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
      "startDate": "2026-12-01",
      "endDate": "2026-12-10",
      "startTime": "08:00:00",
      "endTime": "11:00:00"
    }
  ]
}
```

### 4.6 Sharing payment links & customer payment flows

Once a Super Admin approves/verifies the campaign (`status: "approved"`, `payment_status: "unpaid"`):

#### A. Share checkout link with customer (`POST /api/v1/campaigns/:id/share-payment-link`)

```json
{
  "channel": "all",
  "recipientEmail": "rohan@sharmabev.example",
  "recipientPhone": "+919876543210",
  "recipientName": "Rohan Sharma"
}
```

- `channel`: `"all"` (queues Email + SMS if email/phone exist), `"email"`, `"sms"`, or `"whatsapp"`.
- Returns `{ success, campaignId, campaignCode, title, paymentToken, paymentUrl, amount, emailSent, smsSent, whatsappSent, message }`.

#### B. Public Customer Checkout (No Bearer Token — Authenticated by `payment_token`)

1. `GET /api/v1/campaigns/:id/public-checkout?token=<payment_token>`
   Returns campaign details, customer billing fields, GST-inclusive amounts (`budget`, `gstAmount`, `totalAmount`, `paymentBreakdown`), `lastPayment` (when already `paid`), and active `gateways[]` (`code`, `name`, `provider`, `mode`, `publishableKey`, `supportedMethods`).
2. `GET /api/v1/campaigns/:id/public-invoice?token=<payment_token>[&autoPrint=1]`
   Returns HTML GST invoice for preview/printing.
3. `POST /api/v1/campaigns/:id/public-order`
   Body: `{ "token": "<payment_token>", "gateway": "razorpay", "successUrl": "...", "cancelUrl": "..." }`.
   Returns `{ campaignId, code, title, gateway, orderId, amount, amountInPaise, currency: "INR", order, ... }`.
4. `POST /api/v1/campaigns/:id/public-pay`
   Verifies Razorpay signature, creates `Payment`, marks `Invoice` + `GstRecord` paid, ensures active `CampaignQrCode` exists, notifies Advertiser & Customer, and sets `payment_status: "paid"`, `schedule_status: "scheduled"`, while **`status` stays `"approved"`** (ready for IST schedule window or manual `POST /campaigns/:id/start`).

```json
{
  "token": "<payment_token>",
  "gateway": "razorpay",
  "razorpayOrderId": "order_...",
  "razorpayPaymentId": "pay_...",
  "razorpaySignature": "..."
}
```

#### C. Authenticated Direct Online Payment (Optional In-Portal Checkout)

- `POST /api/v1/campaigns/:id/pay` -> returns `{ campaignId, code, title, orderId, amount, currency: "INR", razorpayKey, paymentToken, status, paymentStatus }`.
- `POST /api/v1/campaigns/:id/pay/confirm` (alias `POST /api/v1/campaigns/:id/confirm-payment`) -> accepts `razorpayOrderId`, `razorpayPaymentId`, `razorpaySignature` (plus optional `gateway`, `paymentMethod`, `transactionId`, `amount`, `redirectUrl`).

#### D. Record Offline Payment (`POST /api/v1/campaigns/:id/record-offline-payment`)

Allowed when `status` is `approved`, `live`, `paused`, or `completed` and not already settled offline/online with `payment_id`.

```json
{
  "amount": 53100,
  "currency": "INR",
  "offlineMethod": "neft",
  "referenceNumber": "NEFT-99881122",
  "utrNumber": "AXISCN00998811",
  "bankName": "Axis Bank",
  "branchName": "MG Road",
  "accountHolder": "Sharma Beverages Pvt Ltd",
  "chequeNumber": null,
  "chequeDate": null,
  "transactionId": "TXN-OFF-001",
  "verifiedByName": "Finance Desk",
  "proofUrl": "/uploads/documents/receipt-9988.pdf",
  "remarks": "Verified against bank statement"
}
```

`offlineMethod` supported values in `Payment.model`: `"cash"`, `"cheque"`, `"demand_draft"`, `"neft"`, `"rtgs"`, `"imps"`, `"upi_manual"`, `"bank_transfer"`, `"other"`.

### 4.7 Broadcast execution & manual controls

Payment clearance does **not** bypass schedule or manual start controls:

- **`POST /campaigns/:id/start`** (`campaigns.run`):
  - Requires `payment_status === "paid"` and `status` in `["approved", "paused", "live"]`.
  - In `inventory` mode (`auto_schedule_enabled: true`): clears `manual_pause`, sets `schedule_status: "scheduled"`, and triggers the IST schedule monitor once. If currently inside `startDate..endDate`, `activeDays`, and `broadcastStartTime..broadcastEndTime`, it publishes `PLAY_CAMPAIGN` via MQTT and updates `status: "live"` (provided at least one edge device received dispatch). Otherwise it stays `approved` (`schedule_status: "outside_window"` / `"scheduled"`) until the window begins.
  - In `geofence` mode: sets `manual_pause = false`, `auto_schedule_enabled = true`, `status: "approved"`, `schedule_status: "scheduled"`, and runs geofence sync (publishes policy within 10 minutes of active ad window start; evaluates `advertisementWindow` / `playbackWindow` including overnight shifts; multi-ad campaigns evaluate flight completion across the latest enabled/configured advertisement end timestamp).
- **`POST /campaigns/:id/stop`** or **`POST /campaigns/:id/pause`** (`campaigns.run`):
  - Sets `status: "paused"`, `manual_pause: true`, `schedule_status: "manually_paused"`, and sends `STOP_CAMPAIGN` to targeted edge devices.
  - The automatic IST scheduler will **not** auto-restart a campaign while `manual_pause === true`. Call `/start` to resume.
- **`POST /campaigns/:id/end`** or **`POST /campaigns/:id/complete`** (`campaigns.run`):
  - Permanently sets `status: "completed"`, `schedule_status: "completed"`, `next_run_at: null`, releases all active `CampaignSlot` reservations, and sends `STOP_CAMPAIGN` to edge devices.

### 4.8 Analytics & commuter reviews

**Campaign Overview Analytics (`GET /api/v1/campaigns/analytics` or `/analytics/overview`):**

- Optional query: `ownerType` (`advertiser` | `government`)
- Returns: `isOverview: true`, `totalCampaigns`, `activeCampaigns`, `budget`, `spent`, `impressionsDelivered`, `totalPlaybacks`, `totalScans`, `routes[]`, `daily[]`, `campaigns[]`, `reviewSummary`, `reviews[]`, and `kpis`.

**Single Campaign Analytics (`GET /api/v1/campaigns/:id/analytics`):**

- Enforces ownership (`403 AUTH_FORBIDDEN` if caller is not the campaign's advertiser/creator or admin).
- Returns KPIs (`totalBudget`, `spent`, `impressions`, `totalPlaybacks`, `totalQrScans`, `status`, `paymentStatus`), `daily[]`, `targets[]`, `qrCode`, `deliveryMode`, and schedule metadata.

**Campaign Commuter Reviews (`GET /api/v1/campaigns/:id/reviews`):**

- Owner-scoped (`campaigns.read`).
- Returns `{ count, averages: { driver, bus, service }, reviews: [{ id, campaignId, driverRating, busRating, serviceRating, comment, createdAt, vehicleId, busNumber, edgeDeviceId, edgeBoxId, driverId }] }`.

### 4.9 Public QR scan & commuter feedback (`/api/v1/qr`, rate-limited 100 req / 15 min, no auth)

When transit screens display the campaign QR code (`https://<api-origin>/api/v1/qr/<qrCode>`):

1. `GET /api/v1/qr/:code` (or `/qr/scan/:code`) logs the `QrScan`, increments `scan_count`, and redirects (`302`) to `<FRONTEND_URL>/qr/:code?scan=<scanToken>`. Append `?json=true` (or `?json=1`) for a JSON response: `{ success: true, campaignId, campaignCode, redirectUrl, scanCount }`.
2. `GET /api/v1/qr/scan/:code/landing[?scan=<scanToken>]` returns landing metadata: `campaign` (`brandName`, `title`, `description`), `redirectUrl`, `scanToken`, `qrScanId`.
3. `POST /api/v1/qr/:code/review` submits public passenger feedback:

```json
{
  "driverRating": 5,
  "busRating": 4,
  "serviceRating": 5,
  "comment": "Clean bus and clear screen.",
  "qrScanId": 88,
  "scanToken": "<token from landing response>"
}
```

- `driverRating`, `busRating`, `serviceRating` must be integers `1..5`.
- `scanToken` is required (`comment` optional, max 1000 characters).

---

## 5. Recommended app integration flow

1. Authenticate as `ROLE-ADVERTISER` (`POST /auth/login-email` or `/login-phone` + OTP if challenged; fetch `GET /auth/me`).
2. **Inventory targeting:** Call `GET /campaigns/fleet-options` to pick fleets/routes/vehicles/screens and call `GET /campaigns/slots/availability` for date/time conflict validation.
   **OR Geofence targeting:** Optionally search places via `POST /google-apis/demo/places`, then validate coverage & conflicts via `POST /campaigns/targeting/preview` and `POST /campaigns/targeting/availability`.
3. Capture external Customer/Client billing details (`clientName`, `clientCompany`, `clientPhone`, `clientEmail`, address) and queue local media selections on-device.
4. At final submission, upload media via `POST /uploads` / `POST /uploads/video`, then call `POST /campaigns` (`status: "pending_approval"` or `"draft"` followed by `POST /campaigns/:id/submit`).
5. **Wait for Super Admin approval** (`status` moves `pending_approval -> approved`).
6. Send customer checkout link via `POST /campaigns/:id/share-payment-link`, record offline settlement via `POST /campaigns/:id/record-offline-payment`, or process customer payment on the public `/campaigns/:id/public-checkout` flow (`public-order` -> `public-pay`).
7. Verify `payment_status === "paid"`, then start/pause/resume/end broadcast via `POST /campaigns/:id/start`, `/stop`, `/end`.
8. Monitor performance with `GET /campaigns/analytics`, `GET /campaigns/:id/analytics`, `GET /campaigns/:id/locations` (geofence), `GET /campaigns/:id/reviews`, `/reports`, and `/billing/*`.

---

## 6. Campaign status transitions

```text
draft ──(POST /submit)──▶ pending_approval
                             │
          ┌──────────────────┴──────────────────┐
          ▼ (Super Admin reject)                ▼ (Super Admin approve/verify)
       rejected                              approved (payment_status: unpaid)
          │                                     │
          └──(POST /submit after edit)          ├──(public-pay / pay/confirm / offline pay)
                                                ▼
                                             approved (payment_status: paid, scheduled)
                                                │
                             ┌──────────────────┴──────────────────┐
                             ▼ (IST window auto-start or /start)   │
                           live ◀─────────(POST /start)────────▶ paused
                             │                                     │
                             └──────▶ completed ◀──────────────────┘
                            (POST /end, /complete, or flight end_date/time passed)
```
