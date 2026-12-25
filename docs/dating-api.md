# YouMate dating API

All new YouMate-owned data is stored in the PostgreSQL **dating** schema in the existing **career** database. The existing **medusa.users** table remains the canonical account table. Do not create dating.users and do not change any service's global Hibernate default schema (medusa).

## Deployment order

1. Apply database/dating_schema.sql once to the career database using the database migration/deployment process.
2. Set Zoho CPaaS credentials and the approved SMS template on auth_app_service.
3. Set YOUMATE_ADMIN_ROLE_IDS on admin_app_service to the actual administrator role ID(s) in the existing user-role model. It defaults to 1 only as a deployment default.
4. Deploy the five service branches after CI/build review.
5. Configure the API gateway to route the paths below to their respective services.
6. Connect the Flutter Bloc repositories to these endpoints. The app's sample-data warning still applies until this is done.

## Authentication — auth_app_service

The send and verify routes are public; the returned access token is used for all other routes.

| Method | Path | Purpose |
|---|---|---|
| POST | /youmate/auth/otp/send | Send a phone OTP through Zoho CPaaS |
| POST | /youmate/auth/otp/verify | Verify OTP, reuse/create medusa.users account, return existing JWT format |
| POST | /youmate/auth/refresh-token | Refresh YouMate access/refresh token pair without exposing internal phone-only email aliases |

Send body:

~~~json
{"phone":"+919876543210"}
~~~

Verify body:

~~~json
{"phone":"+919876543210","otp":"123456","name":"A YouMate member"}
~~~

The OTP is valid for five minutes, has a five-attempt verification limit and the send endpoint permits at most three sends for one phone in a fifteen-minute window. Refresh body: {"refreshToken":"<refresh-token>"}. Existing role-4 accounts are reused by phone. A phone linked to another account role is rejected rather than creating a duplicate identity. New phone-first accounts get an internal .invalid email alias for compatibility with the existing JWT subject lookup; the alias is not returned as the user's email.

Required environment:
- YOUMATE_ZOHO_CPAAS_API_KEY
- YOUMATE_ZOHO_CPAAS_SENDER_KEY
- Exactly one of YOUMATE_ZOHO_CPAAS_TEMPLATE_KEY or YOUMATE_ZOHO_CPAAS_TEMPLATE_ALIAS
- Optional YOUMATE_ZOHO_CPAAS_BASE_URL (defaults to https://cpaas.zoho.in/v1.1)

The sender and message template must already be approved/configured in Zoho CPaaS. No secret values belong in Git.

## Profile and discovery — profile_app_service

All routes require Authorization: Bearer <access-token>.

| Method | Path | Purpose |
|---|---|---|
| GET | /dating/profile/me | Read own dating profile |
| PUT | /dating/profile/me | Update shared account fields and dating-specific profile/interests |
| GET | /dating/preferences/me | Read discovery preferences |
| PUT | /dating/preferences/me | Save age, distance, gender and relationship-goal preferences |
| GET | /dating/discover?page=0&size=20 | Find eligible profiles, excluding swiped/blocked users |
| GET | /dating/profile/{userId} | Read another discoverable profile |
| POST | /dating/profile/photos | Add an HTTPS photo URL (upload file using the existing media flow first) |
| DELETE | /dating/profile/photos/{photoId} | Remove own photo |

Profile body fields: name, gender, dateOfBirth, city, state, country, headline, aboutMe, relationshipGoal, occupation, education, latitude, longitude, isDiscoverable, interests[].
Preference body fields: minAge, maxAge, distanceKm, genderPreferences[], relationshipGoals[]. Dating is restricted to adults (18+). Profile images are stored as HTTPS URLs in the dating schema; actual media storage should use the service's existing S3 upload implementation.

## Connections, safety and messages — communication_app_service

All routes require an access token.

| Method | Path | Purpose |
|---|---|---|
| POST | /dating/swipes | Create/update LIKE or PASS action |
| GET | /dating/matches | List active mutual matches |
| DELETE | /dating/matches/{matchId} | Unmatch |
| POST | /dating/blocks/{targetUserId} | Block user and close active match |
| GET | /dating/blocks | List blocked users |
| DELETE | /dating/blocks/{targetUserId} | Unblock |
| POST | /dating/reports | Report another user |
| POST | /dating/matches/{matchId}/messages | Send text message |
| GET | /dating/matches/{matchId}/messages?beforeId=0&size=30 | Read message history |
| PATCH | /dating/messages/{messageId}/read | Mark received message as read |

Swipe body: {"targetUserId":123,"action":"LIKE"}.
Report body: {"reportedUserId":123,"category":"FAKE_PROFILE","details":"Optional details"}.
Message body: {"body":"Hello"}.

The REST message endpoints persist dating conversations in dating.messages. They do not, by themselves, establish a Socket.IO real-time connection. The existing socket_chat_app currently stores its own thread/message data under medusa; keep it unchanged until a separate real-time adapter is designed and tested. Do not point it at dating.messages by changing its global schema.

## Date plans, saved places, gifts and offers — workspace_app_service

All routes require an access token.

| Method | Path | Purpose |
|---|---|---|
| POST | /dating/date-plans | Create a date invitation for the other member in an active match |
| GET | /dating/date-plans | List invitations created by or sent to current user |
| PATCH | /dating/date-plans/{datePlanId}/response | Accept/decline an invitation |
| DELETE | /dating/date-plans/{datePlanId} | Cancel own date plan |
| GET | /dating/places/saved | List saved places |
| POST | /dating/places/saved | Save a Google Place |
| DELETE | /dating/places/saved/{googlePlaceId} | Remove saved place |
| GET | /dating/gifts?category=flowers | List active gifts |
| POST | /dating/gifts/{giftId}/click | Track affiliate click and return affiliate URL |
| GET | /dating/offers?city=Delhi | List approved, currently valid business offers |

Date plan body:

~~~json
{"matchId":55,"title":"Coffee date","scheduledAt":"2027-01-05T18:30:00+05:30","googlePlaceId":"...","placeName":"...","address":"...","notes":"..."}
~~~

Date plan response body: {"response":"ACCEPTED"}.
Saved place body: {"googlePlaceId":"...","placeName":"...","address":"...","latitude":28.6,"longitude":77.2,"mapsUrl":"https://..."}.

Places are discovered live through Google Places API (New) from the Flutter app; the service only persists saved place references and user-entered date-plan venue details. The backend does not proxy Google Places requests yet.

## Administration — admin_app_service

Requires a valid access token whose role ID is included in YOUMATE_ADMIN_ROLE_IDS (comma-separated). Configure this to the real admin role ID(s) before deployment.

| Method | Path | Purpose |
|---|---|---|
| GET | /admin/dating/reports?status=PENDING&page=0&size=20 | Review safety reports |
| PATCH | /admin/dating/reports/{reportId} | Set REVIEWED, ACTIONED or DISMISSED |
| GET | /admin/dating/gifts | List gift catalogue including inactive records |
| POST | /admin/dating/gifts | Create gift / affiliate record |
| PUT | /admin/dating/gifts/{giftId} | Update gift |
| DELETE | /admin/dating/gifts/{giftId} | Soft-disable gift |
| GET | /admin/dating/offers?status=PENDING | List business offers |
| POST | /admin/dating/offers | Create an offer |
| PATCH | /admin/dating/offers/{offerId} | Approve, reject, expire or feature offer |

Admin report body: {"status":"ACTIONED","resolutionNotes":"Reviewed and actioned"}.
Admin gift writes require title and an HTTPS affiliate URL. Admin offer writes require business name and title.

## Tables in the dating schema

mobile_otp_challenges, profiles, profile_photos, profile_interests, preferences, swipes, matches, user_blocks, user_reports, messages, date_plans, saved_places, gifts, gift_clicks, partner_offers.

User IDs intentionally remain scalar references to medusa.users.id because the existing services treat medusa.users as the canonical account store. New dating tables do not create duplicate user/account records.

## Known integration and release work

- Run the SQL migration against a backup/staging database first, then production. The services have ddl-auto=none; they will not create these tables automatically.
- Confirm the exact Zoho CPaaS sender key, template key/alias, SMS approval and successful delivery before enabling phone signup.
- Confirm the actual admin role ID(s) and configure YOUMATE_ADMIN_ROLE_IDS.
- Build all five Spring services and run integration tests against a staging career database. The GitHub connector used to prepare these changes cannot execute Gradle builds or deployment tests.
- Flutter still needs repositories/Bloc wiring to replace sample profile, match, chat, date-plan, gift and offer data with these APIs.
- Real-time chat, remote push delivery for dating events, payment/merchant settlement, table reservation provider integration, image-upload handoff and user moderation actions (such as account suspension) need separate integration work before calling the product production-ready.
- Existing service config files contain committed credentials/secrets. Rotate those exposed credentials and move runtime secrets to a secret manager/environment before production use; do not copy them into new files.
