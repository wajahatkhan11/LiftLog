# LiftLog – Database Schema Specification
### Database Name: `liftlog_db`

This document defines the schema design, field types, constraints, embedded documents, nested arrays, and relationship models for the LiftLog gym workout and progress tracking system.

---

## 1. Schema Architecture Overview

MongoDB is a document-oriented database. LiftLog uses a hybrid model of **embedding** and **referencing**:
- **Embedding:** Workouts embed an array of exercises, which in turn embed an array of sets (`workouts.exercises[].sets[]`). This model ensures atomic reads and writes of entire workout sessions without multi-table relational joins.
- **Referencing:** The `userId` field acts as the foreign reference across collections (`workouts`, `personal_records`, `body_progress`, `nutrition`) linking documents back to `users.userId`.
- **Relational Joins:** The `$lookup` aggregation operator is demonstrated to dynamically join `workouts` with `users` and `exercises` for rich aggregated reports.

```
┌──────────────────┐            ┌──────────────────┐
│      users       │            │    exercises     │
├──────────────────┤            ├──────────────────┤
│ userId (PK)      │            │ _id              │
│ name             │            │ name (unique)    │
│ weightKg         │            │ muscleGroup      │
│ heightCm         │            │ exerciseType     │
│ fitnessGoal      │            │ equipment        │
└────────┬─────────┘            └────────▲─────────┘
         │                               │
         │ userId                        │ ($lookup on exercise name)
         ▼                               │
┌────────────────────────────────────────┴─────────┐
│                    workouts                      │
├──────────────────────────────────────────────────┤
│ _id                                              │
│ userId                                           │
│ workoutName                                      │
│ date (ISODate)                                   │
│ durationMinutes                                  │
│ totalVolumeKg                                    │
│ exercises: [                                     │
│   {                                              │
│     name, muscleGroup,                           │
│     sets: [ { setNumber, weight, reps } ]        │
│   }                                              │
│ ]                                                │
└────────┬───────────────────────┬─────────────────┘
         │                       │
         ▼                       ▼
┌──────────────────┐    ┌──────────────────┐
│ personal_records │    │  body_progress   │
├──────────────────┤    ├──────────────────┤
│ userId           │    │ userId           │
│ exerciseName     │    │ date (ISODate)   │
│ currentPR        │    │ weightKg         │
│ history: [...]   │    │ measurements     │
└──────────────────┘    └──────────────────┘
```

---

## 2. Collections Specification

### 1. `users` Collection

Stores athlete profile, body metrics, and training preferences.

| Field | Type | Required | Description |
|---|---|---|---|
| `_id` | ObjectId | Yes | Unique MongoDB primary key |
| `userId` | String | Yes | Unique athlete identifier (e.g., `"demo_user"`) |
| `name` | String | Yes | Athlete full name |
| `email` | String | Yes | Email address |
| `age` | Number (Int32) | Yes | Athlete age |
| `gender` | String | Yes | `"Male"` or `"Female"` |
| `weightKg` | Number (Double) | Yes | Current body weight in kilograms |
| `heightCm` | Number (Double) | Yes | Height in centimeters |
| `fitnessGoal` | String | Yes | `"muscle_gain"`, `"maintenance"`, or `"fat_loss"` |
| `activityLevel` | String | Yes | `"sedentary"`, `"light"`, `"moderate"`, `"very_active"` |
| `joinedDate` | Date (ISODate) | Yes | Account creation timestamp |
| `createdAt` | Date (ISODate) | Yes | Document creation timestamp |

#### Sample Document:
```json
{
  "_id": { "$oid": "6740b9000000000000000001" },
  "userId": "demo_user",
  "name": "Alex Mercer",
  "email": "alex.mercer@liftlog.com",
  "age": 24,
  "gender": "Male",
  "weightKg": 78.5,
  "heightCm": 180,
  "fitnessGoal": "muscle_gain",
  "activityLevel": "moderate",
  "joinedDate": { "$date": "2026-08-15T00:00:00.000Z" },
  "createdAt": { "$date": "2026-08-15T00:00:00.000Z" }
}
```

---

### 2. `exercises` Collection

Predefined and custom movement library categorized by anatomy and equipment.

| Field | Type | Required | Description |
|---|---|---|---|
| `_id` | ObjectId | Yes | Primary key |
| `name` | String | Yes | Unique exercise title |
| `muscleGroup` | String | Yes | `"Chest"`, `"Back"`, `"Shoulders"`, `"Biceps"`, `"Triceps"`, `"Legs"`, `"Abs"` |
| `exerciseType` | String | Yes | `"Compound"` or `"Isolation"` |
| `equipment` | String | Yes | `"Barbell"`, `"Dumbbell"`, `"Cable"`, `"Machine"`, `"Bodyweight"` |
| `description` | String | No | Form cues and target anatomy |

#### Sample Document:
```json
{
  "_id": { "$oid": "6740b9000000000000000002" },
  "name": "Barbell Bench Press",
  "muscleGroup": "Chest",
  "exerciseType": "Compound",
  "equipment": "Barbell",
  "description": "Primary compound chest exercise targeting pectoralis major and triceps."
}
```

---

### 3. `workouts` Collection (Embedded Documents & Nested Arrays)

Demonstrates 2-level document nesting: a workout session contains an array of exercises, and each exercise contains an array of set documents.

| Field | Type | Required | Description |
|---|---|---|---|
| `_id` | ObjectId | Yes | Unique workout session ID |
| `userId` | String | Yes | Foreign reference to `users.userId` |
| `workoutName` | String | Yes | Session title (e.g., `"Push Day A"`) |
| `date` | Date (ISODate) | Yes | Session timestamp |
| `dateString` | String | Yes | Date formatted as `"YYYY-MM-DD"` |
| `durationMinutes` | Number | Yes | Total duration of the workout |
| `notes` | String | No | Athlete session reflections |
| `totalVolumeKg` | Number | Yes | Calculated total weight lifted: $\sum (\text{weight} \times \text{reps})$ |
| `exercises` | Array of Objects | Yes | Array of embedded exercise objects |
| `exercises[].name` | String | Yes | Exercise name |
| `exercises[].muscleGroup` | String | Yes | Muscle group category |
| `exercises[].sets` | Array of Objects | Yes | Nested array of completed sets |
| `exercises[].sets[].setNumber` | Number | Yes | 1-based set order |
| `exercises[].sets[].weight` | Number | Yes | Load in kg |
| `exercises[].sets[].reps` | Number | Yes | Repetitions completed |
| `createdAt` | Date (ISODate) | Yes | Creation timestamp |

#### Sample Document:
```json
{
  "_id": { "$oid": "6740b9000000000000000010" },
  "userId": "demo_user",
  "workoutName": "Push Day B - Heavy Bench",
  "date": { "$date": "2026-11-18T17:30:00.000Z" },
  "dateString": "2026-11-18",
  "durationMinutes": 65,
  "notes": "HIT 100KG BENCH PRESS! Milestone achieved!",
  "totalVolumeKg": 3308,
  "exercises": [
    {
      "name": "Barbell Bench Press",
      "muscleGroup": "Chest",
      "sets": [
        { "setNumber": 1, "weight": 85, "reps": 8 },
        { "setNumber": 2, "weight": 95, "reps": 5 },
        { "setNumber": 3, "weight": 100, "reps": 3 }
      ]
    },
    {
      "name": "Overhead Shoulder Press",
      "muscleGroup": "Shoulders",
      "sets": [
        { "setNumber": 1, "weight": 55, "reps": 8 },
        { "setNumber": 2, "weight": 60, "reps": 6 },
        { "setNumber": 3, "weight": 65, "reps": 4 }
      ]
    }
  ],
  "createdAt": { "$date": "2026-11-18T17:30:00.000Z" }
}
```

---

### 4. `personal_records` Collection

Maintains the user's best lifting performances and historical progression steps.

| Field | Type | Required | Description |
|---|---|---|---|
| `_id` | ObjectId | Yes | Record primary key |
| `userId` | String | Yes | Athlete reference |
| `exerciseName` | String | Yes | Exercise name |
| `muscleGroup` | String | Yes | Muscle group category |
| `currentPR` | Number | Yes | Highest weight in kg ever logged |
| `previousPR` | Number | Yes | Previous record in kg |
| `repsAtPR` | Number | Yes | Repetitions completed at current PR |
| `dateAchieved` | Date (ISODate) | Yes | Timestamp when PR was achieved |
| `previousDateAchieved`| Date (ISODate) | No | Timestamp of previous record |
| `progressPercentage` | Number | Yes | Percentage improvement: $\frac{\text{currentPR} - \text{prevPR}}{\text{prevPR}} \times 100$ |
| `history` | Array of Objects | Yes | Chronological breakthrough records |

#### Sample Document:
```json
{
  "_id": { "$oid": "6740b9000000000000000020" },
  "userId": "demo_user",
  "exerciseName": "Barbell Bench Press",
  "muscleGroup": "Chest",
  "currentPR": 100,
  "previousPR": 95,
  "repsAtPR": 3,
  "dateAchieved": { "$date": "2026-11-18T17:30:00.000Z" },
  "previousDateAchieved": { "$date": "2026-11-09T09:00:00.000Z" },
  "progressPercentage": 5.26,
  "history": [
    { "weight": 90, "reps": 6, "date": { "$date": "2026-10-25T09:30:00.000Z" } },
    { "weight": 92.5, "reps": 5, "date": { "$date": "2026-11-01T11:00:00.000Z" } },
    { "weight": 95, "reps": 5, "date": { "$date": "2026-11-09T09:00:00.000Z" } },
    { "weight": 100, "reps": 3, "date": { "$date": "2026-11-18T17:30:00.000Z" } }
  ]
}
```

---

### 5. `nutrition` Collection

Stores scientific calorie expenditure calculations and food suggestions.

| Field | Type | Required | Description |
|---|---|---|---|
| `_id` | ObjectId | Yes | Document primary key |
| `userId` | String | Yes | Athlete reference |
| `age` | Number | Yes | User age |
| `weightKg` | Number | Yes | User weight |
| `heightCm` | Number | Yes | User height |
| `gender` | String | Yes | `"Male"` or `"Female"` |
| `activityLevel` | String | Yes | Activity multiplier factor |
| `fitnessGoal` | String | Yes | Goal calorie adjustment |
| `bmr` | Number | Yes | Basal Metabolic Rate (Mifflin-St Jeor formula) |
| `tdee` | Number | Yes | Total Daily Energy Expenditure |
| `targetCalories` | Number | Yes | Daily calorie target |
| `proteinGrams` | Number | Yes | Protein target (g) |
| `carbsGrams` | Number | Yes | Carbohydrates target (g) |
| `fatGrams` | Number | Yes | Dietary fats target (g) |
| `foodSuggestions` | Array of Objects | Yes | Local dataset of healthy food ideas |
| `updatedAt` | Date (ISODate) | Yes | Last recalculation date |

#### Sample Document:
```json
{
  "_id": { "$oid": "6740b9000000000000000030" },
  "userId": "demo_user",
  "age": 24,
  "gender": "Male",
  "weightKg": 78.5,
  "heightCm": 180,
  "activityLevel": "moderate",
  "fitnessGoal": "muscle_gain",
  "bmr": 1785,
  "tdee": 2767,
  "targetCalories": 3000,
  "proteinGrams": 175,
  "carbsGrams": 375,
  "fatGrams": 85,
  "foodSuggestions": [
    {
      "name": "Oatmeal with Whey Protein & Banana",
      "category": "Breakfast",
      "portion": "100g oats + 1 scoop whey + 1 banana",
      "calories": 550,
      "protein": 35,
      "carbs": 80,
      "fat": 9
    }
  ],
  "updatedAt": { "$date": "2026-11-20T12:00:00.000Z" }
}
```

---

### 6. `body_progress` Collection

Time-series weigh-in logs and body circumference measurements.

| Field | Type | Required | Description |
|---|---|---|---|
| `_id` | ObjectId | Yes | Log primary key |
| `userId` | String | Yes | Athlete reference |
| `date` | Date (ISODate) | Yes | Weigh-in timestamp |
| `dateString` | String | Yes | Formatted date string (`"YYYY-MM-DD"`) |
| `weightKg` | Number | Yes | Scale weight in kg |
| `bodyFatPercentage` | Number | No | Estimated body fat percentage |
| `measurements` | Object | No | Body circumferences (chest, arms, waist, thighs in cm) |
| `notes` | String | No | Observation notes |
| `createdAt` | Date (ISODate) | Yes | Creation timestamp |

#### Sample Document:
```json
{
  "_id": { "$oid": "6740b9000000000000000040" },
  "userId": "demo_user",
  "date": { "$date": "2026-11-19T08:00:00.000Z" },
  "dateString": "2026-11-19",
  "weightKg": 78.5,
  "bodyFatPercentage": 14.7,
  "measurements": {
    "chestCm": 102.5,
    "armsCm": 38.0,
    "waistCm": 82.0,
    "thighsCm": 59.0
  },
  "notes": "Hit 78.5kg goal weight! Arms up to 38cm.",
  "createdAt": { "$date": "2026-11-19T08:00:00.000Z" }
}
```

---

## 3. Database Indexes Specification

| Collection | Index Key | Type | Name | Purpose |
|---|---|---|---|---|
| `users` | `{ userId: 1 }` | Unique Single Field | `idx_users_userId_unique` | Ensures unique athlete ID and $O(1)$ profile lookups |
| `exercises` | `{ name: 1 }` | Unique Single Field | `idx_exercises_name_unique` | Prevents duplicate exercises |
| `exercises` | `{ muscleGroup: 1 }` | Single Field | `idx_exercises_muscleGroup` | Speeds up category filtering chips in UI |
| `workouts` | `{ userId: 1, date: -1 }` | Compound Index | `idx_workouts_userId_date` | Optimizes chronological queries of user workout history |
| `workouts` | `{ "exercises.name": 1 }` | Multikey Index | `idx_workouts_exercises_name` | Accelerates search by exercise name inside nested array |
| `workouts` | `{ "exercises.muscleGroup": 1 }` | Multikey Index | `idx_workouts_exercises_muscleGroup` | Speeds up muscle group aggregations |
| `personal_records`| `{ userId: 1, exerciseName: 1 }` | Unique Compound | `idx_pr_userId_exerciseName_unique` | Ensures each user has exactly 1 PR document per exercise |
| `body_progress`| `{ userId: 1, date: -1 }` | Compound Index | `idx_body_progress_userId_date` | Optimizes progress chart time-series sorting |
| `nutrition` | `{ userId: 1 }` | Unique Single Field | `idx_nutrition_userId_unique` | Enforces 1 active nutrition plan per athlete |
| `store` | `{ name: 1 }` | Single Field | `idx_store_name` | Fast alphabetical product search |
| `store` | `{ category: 1, price: 1 }` | Compound Index | `idx_store_category_price` | Category filtering sorted by budget / price |
| `store` | `{ rating: -1 }` | Single Field | `idx_store_rating` | Fast sorting by top customer reviews |
| `store` | `{ tags: 1 }` | Multikey Index | `idx_store_tags_multikey` | Accelerates search by product feature tags |

---

### 7. `store` Collection

Product catalog of gym supplements, training gear, equipment, and accessories.

| Field | Type | Required | Description |
|---|---|---|---|
| `_id` | ObjectId | Yes | Product primary key |
| `name` | String | Yes | Product name |
| `category` | String | Yes | Category (Protein, Pre-Workout, Creatine, Vitamins, Accessories, Apparel, Equipment) |
| `price` | Number | Yes | Price in PKR |
| `description` | String | No | Product details |
| `brand` | String | No | Manufacturer brand name |
| `servings` | Number | No | Total servings (for supplements) |
| `weight` | String | No | Net weight or package size |
| `rating` | Number | No | Customer star rating (1-5) |
| `tags` | Array of String | No | Feature keywords (indexed multikey) |
| `inStock` | Boolean | Yes | Availability flag |
| `createdAt` | Date (ISODate) | Yes | Creation timestamp |

#### Sample Document:
```json
{
  "_id": { "$oid": "6b03ef1f7ebf3d7c26162dbe" },
  "name": "Gold Standard Whey Protein",
  "category": "Protein",
  "price": 8500,
  "description": "24g protein per scoop. Industry-leading whey isolate blend for muscle recovery.",
  "brand": "Optimum Nutrition",
  "servings": 74,
  "weight": "5 lbs",
  "rating": 4.8,
  "tags": ["whey isolate", "muscle recovery", "best seller"],
  "inStock": true,
  "createdAt": { "$date": "2026-11-23T07:45:35.271Z" }
}
```
