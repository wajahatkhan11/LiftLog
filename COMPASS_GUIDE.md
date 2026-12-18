# MongoDB Compass Visualization & Data Guide
### Database: `liftlog_db`

This guide explains how to view, inspect, and import the complete LiftLog semester project data in **MongoDB Compass**.

---

## 1. Direct Connection in MongoDB Compass (Recommended)

1. Launch **MongoDB Compass**.
2. In the connection string bar, enter:
   ```text
   mongodb://127.0.0.1:27017
   ```
3. Click **Connect**.
4. In the left navigation pane, select the database: **`liftlog_db`**.
5. You will see all **8 collections** populated with extensive gym tracking data:
   - `users` (10 Athlete profiles, with **Wajahat** as primary athlete)
   - `exercises` (59 gym movements across 8 muscle groups)
   - `workouts` (85 detailed workout sessions spanning 6 months with embedded exercises & sets)
   - `personal_records` (20 tracked movements with multi-step milestones & progress %)
   - `nutrition` (3 Nutrition plans & 35 local nutrient-dense food suggestions)
   - `body_progress` (50 chronological weigh-in logs spanning 6 months with circumferences)
   - `store` (50 gym supplements, gear, accessories & equipment with pictures and prices)
   - `orders` (30 purchases across multiple payment methods and order statuses)

---

## 2. Dedicated Data Folder for MongoDB Compass

A dedicated folder containing all database collections as clean, pretty-printed JSON files is located at:
📁 **`LiftLog/database/compass_data/`**

### Exported Collection Files:
| File | Collection Name | Document Count | Description |
| :--- | :--- | :---: | :--- |
| **`users.json`** | `users` | 10 | Athlete accounts (**Wajahat**, Sarah, Hamza, Bilal, Ayesha, Usman, Zainab, Daniyal, Maryam, Farhan) |
| **`exercises.json`** | `exercises` | 59 | Predefined exercise movements across 8 muscle groups |
| **`workouts.json`** | `workouts` | 85 | Workouts with embedded exercises, nested sets, volume & notes |
| **`personal_records.json`**| `personal_records`| 20 | PR milestones with progress % and full chronological history |
| **`nutrition.json`** | `nutrition` | 3 | Caloric/macro targets and Pakistani budget-friendly food items |
| **`body_progress.json`** | `body_progress` | 50 | Chronological weigh-ins & circumference measurements |
| **`store.json`** | `store` | 50 | Supplements & equipment with image URLs, tags & pricing |
| **`orders.json`** | `orders` | 30 | Purchase orders across Delivered, In Transit, Confirmed statuses |
| **TOTAL** | **8 Collections** | **307** | **Complete Dataset ready for demonstration in MongoDB Compass** |

---

## 3. How to Import Data into MongoDB Compass (Manual Import)

If you are setting up on a new machine or want to restore a collection:

1. Open **MongoDB Compass** and click **`Create database`**:
   - **Database Name:** `liftlog_db`
   - **Collection Name:** `users`
2. Open the newly created collection (e.g., `users`).
3. Click the **`Add Data`** button at the top $\to$ select **`Import JSON or CSV file`**.
4. Browse to `LiftLog/database/compass_data/` and select `users.json`.
5. Select **JSON** format and click **`Import`**.
6. Repeat for any other collections as needed.

---

## 4. Re-exporting Data Dynamically

Whenever new workouts, personal records, or store orders are created through the Flutter app, you can refresh this export anytime by running:
```bash
cd LiftLog/database
node export_for_compass.js
```
The script will query the local MongoDB instance and update all JSON files inside `compass_data/` automatically.
