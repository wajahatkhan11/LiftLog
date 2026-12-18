require("dotenv").config({ path: require("path").join(__dirname, "../.env") });
const { connectDB, getCollection } = require("../config/db");

const BASE = "http://localhost:5000/api/v1";

async function req(method, path, body, token) {
  const headers = { "Content-Type": "application/json" };
  if (token) headers.Authorization = `Bearer ${token}`;
  const res = await fetch(BASE + path, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined
  });
  const json = await res.json().catch(() => ({}));
  return { status: res.status, json };
}

(async () => {
  await connectDB();
  const email = `verify_${Date.now()}@liftlog.test`;
  const pass = "TestPass123";
  let passed = 0;
  let failed = 0;

  function check(label, condition, detail = "") {
    if (condition) {
      console.log(`PASS  ${label}${detail ? " — " + detail : ""}`);
      passed++;
    } else {
      console.log(`FAIL  ${label}${detail ? " — " + detail : ""}`);
      failed++;
    }
  }

  try {
    // 1. Protected route without token -> 401
    const unauth = await req("GET", "/workouts");
    check("1. Protected route rejects unauthenticated request", unauth.status === 401, `HTTP ${unauth.status}`);

    // 2. Register new user -> 201 + no password/passwordHash + empty age/weight/height
    const reg = await req("POST", "/auth/register", { name: "Test Athlete", email, password: pass });
    const regUser = reg.json.data?.user;
    check(
      "2. New user registration (sanitized + empty height/weight/age)",
      reg.status === 201 &&
        !regUser?.password &&
        !regUser?.passwordHash &&
        regUser?.weightKg === null &&
        regUser?.heightCm === null &&
        regUser?.age === null &&
        regUser?.profileCompleted === false,
      `HTTP ${reg.status}`
    );
    const token = reg.json.data?.token;
    const testUserId = reg.json.data?.user?.userId;

    // 3. Verify password is stored hashed in MongoDB (no plain-text password)
    const dbUser = await getCollection("users").findOne({ email });
    const plainTextCount = await getCollection("users").countDocuments({ password: { $exists: true } });
    check(
      "3. Password hashed with bcrypt in MongoDB (0 plain-text users)",
      Boolean(dbUser?.passwordHash?.startsWith("$2")) && plainTextCount === 0,
      `plainTextCount=${plainTextCount}`
    );

    // 4. Duplicate email rejected -> 409
    const dup = await req("POST", "/auth/register", { name: "Dup", email, password: pass });
    check("4. Duplicate email rejected", dup.status === 409, `HTTP ${dup.status}`);

    // 5. Incorrect password rejected -> 401
    const badLogin = await req("POST", "/auth/login", { email, password: "WrongPassword1" });
    check("5. Incorrect password rejected", badLogin.status === 401, `HTTP ${badLogin.status}`);

    // 6. Valid login -> 200
    const okLogin = await req("POST", "/auth/login", { email, password: pass });
    check("6. Valid login returns JWT", okLogin.status === 200 && Boolean(okLogin.json.data?.token));

    // 7. Existing demo user login (migrated bcrypt hash) -> 200
    const demoLogin = await req("POST", "/auth/login", { email: "wajahat@liftlog.com", password: "password123" });
    check("7. Migrated demo user login", demoLogin.status === 200, `HTTP ${demoLogin.status}`);
    const demoToken = demoLogin.json.data?.token;

    // 8. Food catalog searches
    const sLays = await req("GET", "/foods/search?q=Lays");
    const sKfc = await req("GET", "/foods/search?q=" + encodeURIComponent("KFC Kentucky Burger"));
    const sCoke = await req("GET", "/foods/search?q=" + encodeURIComponent("Coca-Cola"));
    const sUnknown = await req("GET", "/foods/search?q=ZzzUnicornSnack999");
    check("8a. Search 'Lays'", sLays.json.count >= 2, `count=${sLays.json.count}`);
    check("8b. Search 'KFC Kentucky Burger'", sKfc.json.data?.[0]?.productId === "kfc_kentucky_burger");
    check("8c. Search 'Coca-Cola'", sCoke.json.count >= 1, `count=${sCoke.json.count}`);
    check("8d. Search unknown product returns 0", sUnknown.json.count === 0);

    // 9. Barcode & QR lookups
    const bLays = await req("GET", "/foods/barcode/0028400090858");
    const qKfc = await req("GET", "/foods/barcode/" + encodeURIComponent("liftlog:product:kfc_kentucky_burger"));
    const bUnknown = await req("GET", "/foods/barcode/2998471639502");
    check("9a. Barcode lookup (Lays 0028400090858)", bLays.status === 200 && bLays.json.data?.productId === "lays_classic_salted");
    check("9b. QR lookup (liftlog:product:kfc_kentucky_burger)", qKfc.status === 200 && qKfc.json.data?.productId === "kfc_kentucky_burger");
    check("9c. Unknown barcode returns 404 + manual search prompt", bUnknown.status === 404 && bUnknown.json.notFound === true);

    // 10. Food logging, per-100g calculation, update serving quantity, daily totals
    const addFood = await req(
      "POST",
      "/nutrition/entries",
      { productId: "lays_classic_salted", mealType: "Snack", entryMode: "grams", quantity: 28 },
      token
    );
    const entryId = addFood.json.data?._id;
    check("10a. Add Lays 28g = 150 kcal", addFood.status === 201 && addFood.json.data?.calories === 150, `cal=${addFood.json.data?.calories}`);

    const updFood = await req("PUT", `/nutrition/entries/${entryId}`, { entryMode: "grams", quantity: 56 }, token);
    check("10b. Update Lays 56g = 300 kcal", updFood.status === 200 && updFood.json.data?.calories === 300, `cal=${updFood.json.data?.calories}`);

    const daily = await req("GET", "/nutrition/daily", null, token);
    check("10c. Daily totals = 300 kcal", daily.status === 200 && daily.json.data?.totals?.calories === 300);

    // 11. Cross-user isolation
    const crossDel = await req("DELETE", `/nutrition/entries/${entryId}`, null, demoToken);
    check("11. Cross-user isolation blocks deleting another user's entry", crossDel.status === 404, `HTTP ${crossDel.status}`);

    // 12. Logout revokes JWT
    const logoutRes = await req("POST", "/auth/logout", null, token);
    const afterLogout = await req("GET", "/auth/me", null, token);
    check("12. Logout revokes JWT token", logoutRes.status === 200 && afterLogout.status === 401);

    // Cleanup test user & test food log
    await getCollection("food_logs").deleteMany({ userId: testUserId });
    await getCollection("revoked_tokens").deleteMany({ userId: testUserId });
    await getCollection("users").deleteOne({ userId: testUserId });

    console.log(`\nSUMMARY: ${passed} passed, ${failed} failed.`);
    process.exit(failed > 0 ? 1 : 0);
  } catch (err) {
    console.error("Verification error:", err);
    process.exit(1);
  }
})();
