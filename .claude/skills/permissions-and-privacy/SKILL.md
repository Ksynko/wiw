---
name: permissions-and-privacy
description: Who can see what in WIW - roles, circles, collection visibility, the surprise rule for reservations, delivery address rules, and the required test matrix. Use for any endpoint, schema, query or screen that exposes wishlists, gifts, reservations, pledges or profile data.
---

# Permissions and privacy

The full table is in `docs/SPEC.md`, section «Хто що бачить» ("who sees what"). These are the rules to hold in code.

## Roles

- **List owner** — creates collections and gifts.
- **Circle member** — a user connected to the list owner, whom the list owner added to one of their circles (Family, Friends, Colleagues).
- **Guest** — anyone with a collection's secret link, no account.

## Rules

1. **A collection is visible to** the list owner; members of the circles it is shared with (`collection_audiences`); guests only if the link is on, and only that collection.
2. **The surprise rule:** the list owner never receives data about reservations or pledges. The list owner gets a separate Pydantic schema without those fields. We don't "hide it on the frontend"; we never send it.
3. **Names** on reservations and pledges are visible only to people in the same circle the action came through (`via_circle_id`). Everyone else sees "Reserved" («Заброньовано»).
4. **Delivery address:** visible to the circles in `address_circles` (Family by default). Guests get it only by email after reserving, if `address_to_guests`. Public endpoints never return the address.
5. **Profile:** the birthday is visible to all circles; other fields to the circles in `profile_circles`.
6. **Circles are private:** a person never learns which circle they are in or who else is in it.
7. **Received gifts** disappear from shared views.

## How to write the code

- **Only `services/permissions.py` decides what is allowed.** Services call it; a router calls a service and decides nothing itself.
- **Filter in SQL, but with parameters from permissions.** Permissions works out what the viewer may see (for example, `viewer_circle_ids`, whether the link is on) and passes it as parameters to the repository. The repository only runs the query with those parameters and doesn't know why they are what they are. Never select "everything" to filter it in Python.
- **The service picks the response schema for the role:** it returns a role-specific schema (DTO). A router can't accidentally send reservation fields to the list owner.
- Any change to these rules only after the owner's approval.

## Tests

Every new endpoint gets a "role × scenario" matrix: list owner, member of the right circle, member of another circle, guest with the link, guest without the link, anonymous. A separate test checks that the list owner's response contains no reservation-related key at all.
