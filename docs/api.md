# CookBuddy API قرارداد

Base URL: http://localhost:4000

## Endpoints

- GET /regions
- GET /countries?region=
- GET /cuisines?country=
- GET /dishes?page=&limit=&region=&country=&cuisine=&difficulty=&maxCookTime=&isVeg=&isPopular=
- GET /dishes/:id
- GET /search?q=&page=&limit=&lang=
- GET /filters

All list endpoints return:

```json
{
  "page": 1,
  "limit": 10,
  "total": 25,
  "data": []
}
```

Dish detail returns:

```json
{
  "id": "...",
  "name": {"en": "..."},
  "region": "...",
  "country": "...",
  "cuisine": "...",
  "difficulty": "Easy",
  "cookTime": 30,
  "isVeg": true,
  "isPopular": false,
  "ingredients": [{"order": 1, "name": {"en": "..."}}],
  "steps": [{"order": 1, "text": {"en": "..."}}],
  "tips": [{"order": 1, "text": {"en": "..."}}],
  "images": ["..."],
  "videoUrl": "...",
  "updatedAt": "2026-02-08T00:00:00.000Z"
}
```
