# LiftLog – Backend REST API Documentation
### Base URL: `http://localhost:5000`

The LiftLog backend is a lightweight Node.js/Express REST API that acts as a secure intermediary between the Flutter frontend and MongoDB.

---

## 1. System Endpoints

### `GET /api/health`
Checks server and database health status.
- **Method:** `GET`
- **Response (200 OK):**
```json
{
  "status": "healthy",
  "application": "LiftLog REST API",
  "database": "MongoDB (liftlog_db)",
  "timestamp": "2026-11-23T01:30:00.000Z"
}
```

---

## 2. User Profile Endpoints

### `GET /api/user`
Retrieves athlete profile details.
- **Method:** `GET`
- **Query Parameters:** `userId` (optional, default: `"demo_user"`)
- **Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "userId": "demo_user",
    "name": "Alex Mercer",
    "email": "alex.mercer@liftlog.com",
    "age": 24,
    "gender": "Male",
    "weightKg": 78.5,
    "heightCm": 180,
    "fitnessGoal": "muscle_gain",
    "activityLevel": "moderate",
    "joinedDate": "2026-08-15T00:00:00.000Z"
  }
}
```

### `PUT /api/user`
Updates user profile information.
- **Method:** `PUT`
- **Request Body:**
```json
{
  "userId": "demo_user",
  "name": "Alex Mercer",
  "age": 24,
  "weightKg": 79.0,
  "heightCm": 180,
  "fitnessGoal": "muscle_gain",
  "activityLevel": "very_active"
}
```
- **Response (200 OK):**
```json
{
  "success": true,
  "message": "User profile updated",
  "data": { ... }
}
```

---

## 3. Exercise Library Endpoints

### `GET /api/exercises`
Retrieves exercises with optional category filter and keyword search.
- **Method:** `GET`
- **Query Parameters:**
  - `muscleGroup` (optional, e.g. `"Chest"`, `"Back"`)
  - `q` (optional search keyword, e.g. `"bench"`)
- **Response (200 OK):**
```json
{
  "success": true,
  "count": 4,
  "data": [
    {
      "_id": "6740b9000000000000000002",
      "name": "Barbell Bench Press",
      "muscleGroup": "Chest",
      "exerciseType": "Compound",
      "equipment": "Barbell",
      "description": "Primary compound chest exercise targeting pectoralis major and triceps."
    }
  ]
}
```

### `POST /api/exercises`
Creates a new custom exercise in MongoDB.
- **Method:** `POST`
- **Request Body:**
```json
{
  "name": "Bulgarian Split Squat",
  "muscleGroup": "Legs",
  "exerciseType": "Compound",
  "equipment": "Dumbbell",
  "description": "Unilateral lower body movement emphasizing quadriceps and glutes."
}
```
- **Response (201 Created):**
```json
{
  "success": true,
  "message": "Exercise created successfully",
  "data": { ... }
}
```

---

## 4. Workout Session Endpoints

### `GET /api/workouts`
Fetches a user's workout sessions sorted chronologically by date descending.
- **Method:** `GET`
- **Query Parameters:**
  - `userId` (optional, default: `"demo_user"`)
  - `exercise` (optional, filters workouts containing exercise name using `$elemMatch`)
  - `startDate` (optional, ISO date string)
  - `endDate` (optional, ISO date string)
  - `limit` (optional, default: `50`)
- **Response (200 OK):**
```json
{
  "success": true,
  "count": 12,
  "data": [
    {
      "_id": "6740b9000000000000000010",
      "userId": "demo_user",
      "workoutName": "Push Day A",
      "date": "2026-11-22T10:00:00.000Z",
      "dateString": "2026-11-22",
      "durationMinutes": 65,
      "notes": "Felt strong and focused.",
      "totalVolumeKg": 4756,
      "exercises": [
        {
          "name": "Barbell Bench Press",
          "muscleGroup": "Chest",
          "sets": [
            { "setNumber": 1, "weight": 80, "reps": 10 },
            { "setNumber": 2, "weight": 85, "reps": 8 },
            { "setNumber": 3, "weight": 90, "reps": 6 }
          ]
        }
      ]
    }
  ]
}
```

### `GET /api/workouts/:id`
Retrieves a single workout session by its MongoDB `ObjectId`.
- **Method:** `GET`
- **Response (200 OK):** Returns single workout document.

### `POST /api/workouts`
Creates a new workout session with embedded exercises and sets. Automatically calculates total volume and updates personal records if higher weights are achieved.
- **Method:** `POST`
- **Request Body:**
```json
{
  "userId": "demo_user",
  "workoutName": "Heavy Push Session",
  "date": "2026-11-23T01:00:00.000Z",
  "durationMinutes": 65,
  "notes": "Lockouts felt explosive.",
  "exercises": [
    {
      "name": "Barbell Bench Press",
      "muscleGroup": "Chest",
      "sets": [
        { "setNumber": 1, "weight": 80, "reps": 10 },
        { "setNumber": 2, "weight": 95, "reps": 6 },
        { "setNumber": 3, "weight": 102.5, "reps": 3 }
      ]
    }
  ]
}
```
- **Response (201 Created):**
```json
{
  "success": true,
  "message": "Workout logged successfully",
  "data": { ... }
}
```

### `PUT /api/workouts/:id`
Updates an existing workout session and recalculates total volume.
- **Method:** `PUT`
- **Response (200 OK):**
```json
{
  "success": true,
  "message": "Workout updated successfully",
  "data": { ... }
}
```

### `DELETE /api/workouts/:id`
Deletes a workout session by ID.
- **Method:** `DELETE`
- **Response (200 OK):**
```json
{
  "success": true,
  "message": "Workout deleted successfully"
}
```

---

## 5. Personal Record Endpoints

### `GET /api/prs`
Lists all personal records for the user sorted by weight descending.
- **Method:** `GET`
- **Response (200 OK):**
```json
{
  "success": true,
  "count": 6,
  "data": [
    {
      "_id": "6740b9000000000000000020",
      "userId": "demo_user",
      "exerciseName": "Deadlift",
      "muscleGroup": "Back",
      "currentPR": 160,
      "previousPR": 155,
      "repsAtPR": 3,
      "dateAchieved": "2026-11-20T18:00:00.000Z",
      "progressPercentage": 3.23,
      "history": [ ... ]
    }
  ]
}
```

### `POST /api/prs/sync`
Recalculates all personal records dynamically from workout history using a multi-stage MongoDB aggregation pipeline (`$match` $\to$ `$unwind` $\to$ `$unwind` $\to$ `$group`).
- **Method:** `POST`
- **Request Body:** `{ "userId": "demo_user" }`
- **Response (200 OK):**
```json
{
  "success": true,
  "message": "PRs synced successfully",
  "data": [ ... ]
}
```

---

## 6. Statistics & Aggregations Endpoints

### `GET /api/stats/summary`
Dashboard KPI metrics aggregation.
- **Method:** `GET`
- **Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "totalWorkouts": 12,
    "workoutsThisWeek": 3,
    "totalVolumeKg": 58428,
    "avgDurationMinutes": 64,
    "latestWeightKg": 78.5,
    "recentPRs": [ ... ],
    "recentWorkouts": [ ... ]
  }
}
```

### `GET /api/stats/muscle-groups`
Groups workout history by muscle group using `$unwind` and `$group`.
- **Method:** `GET`
- **Response (200 OK):**
```json
{
  "success": true,
  "data": [
    { "muscleGroup": "Back", "exercisesDone": 10, "setsCompleted": 28 },
    { "muscleGroup": "Chest", "exercisesDone": 8, "setsCompleted": 24 },
    { "muscleGroup": "Legs", "exercisesDone": 7, "setsCompleted": 20 }
  ]
}
```

### `GET /api/stats/weekly`
Groups workouts by ISO week number using `$isoWeekYear` and `$isoWeek`.
- **Method:** `GET`
- **Response (200 OK):**
```json
{
  "success": true,
  "data": [
    { "year": 2026, "week": 44, "workoutCount": 3, "weeklyVolumeKg": 19799 },
    { "year": 2026, "week": 45, "workoutCount": 2, "weeklyVolumeKg": 9741 }
  ]
}
```

---

## 7. Nutrition Endpoints

### `GET /api/nutrition`
Retrieves current nutrition plan and food suggestions.
- **Method:** `GET`
- **Response (200 OK):**
```json
{
  "success": true,
  "disclaimer": "Nutrition values are automated scientific estimates (Mifflin-St Jeor formula).",
  "data": {
    "userId": "demo_user",
    "age": 24,
    "gender": "Male",
    "weightKg": 78.5,
    "heightCm": 180,
    "fitnessGoal": "muscle_gain",
    "targetCalories": 3000,
    "proteinGrams": 175,
    "carbsGrams": 375,
    "fatGrams": 85,
    "foodSuggestions": [ ... ]
  }
}
```

### `POST /api/nutrition/calculate`
Calculates BMR, TDEE, calories, and macros using the Mifflin-St Jeor equation.
- **Method:** `POST`
- **Request Body:**
```json
{
  "age": 24,
  "weightKg": 78.5,
  "heightCm": 180,
  "gender": "Male",
  "activityLevel": "moderate",
  "fitnessGoal": "muscle_gain"
}
```
- **Response (200 OK):** Returns updated nutrition plan.

### `POST /api/nutrition/budget-plan`
Designs a cost-optimized daily meal plan based on the user's entered budget (in PKR) to meet calorie & protein requirements.
- **Method:** `POST`
- **Request Body:**
```json
{
  "userId": "demo_user",
  "dailyBudgetPKR": 800
}
```
- **Response (200 OK):**
```json
{
  "success": true,
  "disclaimer": "Budget meal plan is an estimate. Actual costs may vary by location and season.",
  "data": {
    "dailyBudgetPKR": 800,
    "totalCostPKR": 800,
    "remainingPKR": 0,
    "totalCalories": 1890,
    "totalProtein": 105,
    "totalCarbs": 217,
    "totalFat": 61,
    "mealsCount": 4,
    "meals": [ ... ]
  }
}
```

---

## 8. Body Progress Endpoints

### `GET /api/body-progress`
Fetches weigh-in records sorted chronologically for graph plotting.
- **Method:** `GET`
- **Query Parameters:** `sort` (`"asc"` for charts, `"desc"` for history table)
- **Response (200 OK):** Returns array of weigh-in entries.

### `POST /api/body-progress`
Logs a new weigh-in with body measurements.
- **Method:** `POST`
- **Request Body:**
```json
{
  "weightKg": 78.8,
  "date": "2026-11-23T08:00:00.000Z",
  "bodyFatPercentage": 14.6,
  "measurements": {
    "chestCm": 103,
    "armsCm": 38.2,
    "waistCm": 82,
    "thighsCm": 59.2
  },
  "notes": "Solid pump, weigh-in before breakfast"
}
```
- **Response (201 Created):** Returns logged entry.

### `DELETE /api/body-progress/:id`
Deletes a weigh-in entry by ID.
- **Method:** `DELETE`
- **Response (200 OK):** `{ "success": true, "message": "Body progress entry deleted" }`

---

## 9. Store / Product Catalog Endpoints

### `GET /api/store`
Retrieves products with optional filtering by category, search term, price range, and sorting.
- **Method:** `GET`
- **Query Parameters:**
  - `category` (e.g., `"Protein"`, `"Pre-Workout"`, `"Creatine"`, `"Vitamins"`, `"Equipment"`)
  - `q` (search substring)
  - `minPrice`, `maxPrice` (price bounds)
  - `budget` (upper price limit)
  - `sort` (`"name"`, `"price_asc"`, `"price_desc"`, `"rating"`)
- **Response (200 OK):** Array of product documents.

### `GET /api/store/categories/summary`
MongoDB aggregation pipeline calculating product count and price statistics per category using `$group`, `$avg`, and `$round`.
- **Method:** `GET`
- **Response (200 OK):**
```json
{
  "success": true,
  "data": [
    { "category": "Accessories", "totalProducts": 5, "minPrice": 800, "maxPrice": 5500, "avgPrice": 2240 },
    { "category": "Protein", "totalProducts": 3, "minPrice": 8500, "maxPrice": 12000, "avgPrice": 9900 },
    { "category": "Equipment", "totalProducts": 3, "minPrice": 1800, "maxPrice": 28000, "avgPrice": 11100 }
  ]
}
```

### `GET /api/store/budget-plan/:budget`
Generates a recommended supplement stack tailored within the athlete's specified budget.
- **Method:** `GET`
- **Example:** `/api/store/budget-plan/5000`
- **Response (200 OK):**
```json
{
  "success": true,
  "budget": 5000,
  "totalCost": 4500,
  "remaining": 500,
  "itemCount": 1,
  "data": [ ... ]
}
```

### `POST /api/store`
Adds a new product to the catalog.
- **Method:** `POST`
- **Request Body:** `{ "name": "...", "category": "...", "price": 4500, ... }`
- **Response (201 Created):** Created product document.

### `PUT /api/store/:id`
Updates product details or price.
- **Method:** `PUT`
- **Response (200 OK):** `{ "success": true, "message": "Product updated" }`

### `DELETE /api/store/:id`
Removes product from the catalog.
- **Method:** `DELETE`
- **Response (200 OK):** `{ "success": true, "message": "Product deleted" }`
