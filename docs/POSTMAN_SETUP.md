# YouMate API Postman collection

Import `postman/YouMate.postman_collection.json` into Postman.

Set collection variables:
- `baseUrl`: `https://api.nvoidai.com`
- `accessToken`: a YouMate access token issued by the separately managed authentication service
- `adminToken`: an existing admin-service JWT for admin-only routes
- IDs: `userId`, `matchId`, `conversationId`, `messageId`, `planId`, `placeId`, `giftId`, `photoId`, `reportId`, `deviceId`, `notificationId`, `deletionRequestId`, `ideaId` and `clientMessageId`

Member requests use `Authorization: Bearer {{accessToken}}`. Admin requests use `Authorization: Bearer {{adminToken}}`. The collection intentionally excludes authentication, OTP, refresh and logout endpoints.

The Flutter app uses the same base URL. Its shared API client adds the current YouMate bearer token centrally through `ApiSession.setAccessToken(token)`. This integration leaves the authentication flow untouched, so the existing auth integration must call that method after it obtains a token.

Service paths are routed through the API host as `/youmate/v1/...`. Flutter does not require a Google Places REST key; Places searches go through the Communication service proxy.
