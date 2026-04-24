import streamlit as st

# ─── Page Config ────────────────────────────────────────────────────────────
st.set_page_config(
    page_title="GERD & Blood Sugar Friendly Meal Builder",
    page_icon="🥗",
    layout="wide",
)

# ─── Custom CSS ──────────────────────────────────────────────────────────────
st.markdown("""
<style>
@import url('https://fonts.googleapis.com/css2?family=DM+Serif+Display&family=DM+Sans:wght@300;400;500;600&display=swap');

html, body, [class*="css"] {
    font-family: 'DM Sans', sans-serif;
}
h1, h2, h3 {
    font-family: 'DM Serif Display', serif;
}

.main { background-color: #F7F5F0; }

.block-container {
    padding-top: 2rem;
    padding-bottom: 2rem;
    max-width: 1200px;
}

.app-header {
    background: linear-gradient(135deg, #2D6A4F 0%, #40916C 60%, #74C69D 100%);
    border-radius: 16px;
    padding: 2rem 2.5rem;
    margin-bottom: 2rem;
    color: white;
}
.app-header h1 { color: white; font-size: 2.2rem; margin: 0 0 0.3rem 0; }
.app-header p  { color: #D8F3DC; margin: 0; font-size: 1rem; font-weight: 300; }

.food-card {
    background: white;
    border-radius: 12px;
    padding: 1rem 1.2rem;
    margin-bottom: 0.6rem;
    border: 1px solid #E8E0D5;
    transition: box-shadow .2s;
}
.food-card:hover { box-shadow: 0 4px 16px rgba(0,0,0,.08); }

.tag {
    display: inline-block;
    border-radius: 20px;
    padding: 2px 10px;
    font-size: 0.72rem;
    font-weight: 600;
    margin-right: 4px;
    margin-top: 4px;
}
.tag-gerd   { background: #D8F3DC; color: #1B4332; }
.tag-bs     { background: #FFF3CD; color: #7D5A00; }
.tag-both   { background: #E8D5F5; color: #4A1A7A; }

/* Nutrition Label */
.nutrition-label {
    background: white;
    border: 3px solid #1a1a1a;
    border-radius: 4px;
    padding: 0.5rem 0.8rem;
    font-family: 'DM Sans', sans-serif;
    max-width: 340px;
    margin: 0 auto;
}
.nutrition-label h2 {
    font-size: 2rem;
    font-weight: 900;
    border-bottom: 8px solid #1a1a1a;
    margin: 0 0 0.2rem 0;
    padding-bottom: 0.2rem;
    font-family: 'DM Sans', sans-serif;
}
.nutrition-label .servings-line {
    font-size: 0.85rem;
    border-bottom: 3px solid #1a1a1a;
    padding-bottom: 0.3rem;
    margin-bottom: 0.2rem;
}
.nutrition-label .calories-row {
    display: flex;
    justify-content: space-between;
    align-items: baseline;
    border-bottom: 5px solid #1a1a1a;
    padding-bottom: 0.2rem;
    margin-bottom: 0.2rem;
}
.nutrition-label .calories-row .label { font-size: 1rem; font-weight: 700; }
.nutrition-label .calories-row .value { font-size: 2.2rem; font-weight: 900; }
.nutrition-label .dv-note {
    font-size: 0.72rem;
    border-bottom: 1px solid #1a1a1a;
    padding-bottom: 0.2rem;
    margin-bottom: 0.15rem;
}
.nutrition-label .nutrient-row {
    display: flex;
    justify-content: space-between;
    font-size: 0.85rem;
    border-bottom: 1px solid #ccc;
    padding: 2px 0;
}
.nutrition-label .nutrient-row.thick { border-bottom: 5px solid #1a1a1a; }
.nutrition-label .nutrient-row .bold { font-weight: 700; }
.nutrition-label .nutrient-row .indent { padding-left: 1.2rem; }
.nutrition-label .footnote {
    font-size: 0.70rem;
    margin-top: 0.3rem;
    border-top: 1px solid #1a1a1a;
    padding-top: 0.3rem;
    line-height: 1.4;
}

.selected-chip {
    display: inline-block;
    background: #2D6A4F;
    color: white;
    border-radius: 20px;
    padding: 4px 14px;
    font-size: 0.82rem;
    font-weight: 500;
    margin: 3px;
}
.warning-box {
    background: #FFF8E1;
    border-left: 4px solid #FFA000;
    border-radius: 0 8px 8px 0;
    padding: 0.7rem 1rem;
    margin-top: 1rem;
    font-size: 0.85rem;
    color: #5D4037;
}
.tip-box {
    background: #E8F5E9;
    border-left: 4px solid #388E3C;
    border-radius: 0 8px 8px 0;
    padding: 0.7rem 1rem;
    margin-top: 0.5rem;
    font-size: 0.85rem;
    color: #1B5E20;
}
.section-header {
    font-size: 1rem;
    font-weight: 600;
    color: #2D6A4F;
    text-transform: uppercase;
    letter-spacing: 0.08em;
    margin: 1.2rem 0 0.5rem 0;
}
</style>
""", unsafe_allow_html=True)

# ─── Food Database ───────────────────────────────────────────────────────────
# Each food: name, category, serving_size, unit, calories, total_fat, sat_fat,
#            trans_fat, cholesterol, sodium, total_carb, fiber, sugar, protein,
#            gerd_friendly, blood_sugar_friendly, notes
FOODS = {
    # ── Proteins ──
    "Grilled Chicken Breast (3 oz)": {
        "category": "Proteins",
        "serving": "3 oz", "cal": 140, "fat": 3, "sat_fat": 0.9,
        "trans_fat": 0, "chol": 70, "sodium": 65, "carb": 0,
        "fiber": 0, "sugar": 0, "protein": 26,
        "gerd": True, "bs": True,
        "notes": "Lean protein; avoid marinades with citrus or tomato.",
    },
    "Baked Salmon (3 oz)": {
        "category": "Proteins",
        "serving": "3 oz", "cal": 175, "fat": 10, "sat_fat": 2,
        "trans_fat": 0, "chol": 54, "sodium": 52, "carb": 0,
        "fiber": 0, "sugar": 0, "protein": 19,
        "gerd": True, "bs": True,
        "notes": "Omega-3 rich; anti-inflammatory.",
    },
    "Hard-Boiled Egg (1 large)": {
        "category": "Proteins",
        "serving": "1 large", "cal": 78, "fat": 5, "sat_fat": 1.6,
        "trans_fat": 0, "chol": 212, "sodium": 62, "carb": 0.6,
        "fiber": 0, "sugar": 0.5, "protein": 6,
        "gerd": True, "bs": True,
        "notes": "High-quality protein; moderate cholesterol.",
    },
    "Canned Tuna in Water (3 oz)": {
        "category": "Proteins",
        "serving": "3 oz", "cal": 100, "fat": 1, "sat_fat": 0.2,
        "trans_fat": 0, "chol": 36, "sodium": 320, "carb": 0,
        "fiber": 0, "sugar": 0, "protein": 22,
        "gerd": True, "bs": True,
        "notes": "Low-fat; watch sodium—rinse before eating.",
    },
    "Turkey Breast Slices (3 oz)": {
        "category": "Proteins",
        "serving": "3 oz", "cal": 90, "fat": 1, "sat_fat": 0.3,
        "trans_fat": 0, "chol": 45, "sodium": 390, "carb": 2,
        "fiber": 0, "sugar": 1, "protein": 18,
        "gerd": True, "bs": True,
        "notes": "Choose low-sodium varieties when possible.",
    },
    "Tofu, Firm (½ cup)": {
        "category": "Proteins",
        "serving": "½ cup", "cal": 94, "fat": 5, "sat_fat": 0.7,
        "trans_fat": 0, "chol": 0, "sodium": 9, "carb": 2,
        "fiber": 0.4, "sugar": 0.7, "protein": 10,
        "gerd": True, "bs": True,
        "notes": "Plant-based; neutral pH—great for GERD.",
    },
    "Lentils, Cooked (½ cup)": {
        "category": "Proteins",
        "serving": "½ cup", "cal": 115, "fat": 0.4, "sat_fat": 0.1,
        "trans_fat": 0, "chol": 0, "sodium": 2, "carb": 20,
        "fiber": 8, "sugar": 1.8, "protein": 9,
        "gerd": False, "bs": True,
        "notes": "Blood sugar–friendly; may worsen GERD in some.",
    },

    # ── Grains & Starches ──
    "Brown Rice, Cooked (½ cup)": {
        "category": "Grains & Starches",
        "serving": "½ cup", "cal": 108, "fat": 0.9, "sat_fat": 0.2,
        "trans_fat": 0, "chol": 0, "sodium": 5, "carb": 22,
        "fiber": 1.8, "sugar": 0.3, "protein": 2.5,
        "gerd": True, "bs": True,
        "notes": "Complex carb; pairs well with lean protein.",
    },
    "Quinoa, Cooked (½ cup)": {
        "category": "Grains & Starches",
        "serving": "½ cup", "cal": 111, "fat": 1.8, "sat_fat": 0.2,
        "trans_fat": 0, "chol": 0, "sodium": 7, "carb": 20,
        "fiber": 2.6, "sugar": 0.9, "protein": 4,
        "gerd": True, "bs": True,
        "notes": "Complete protein grain; alkaline-forming.",
    },
    "Oatmeal, Plain (½ cup dry)": {
        "category": "Grains & Starches",
        "serving": "½ cup dry", "cal": 150, "fat": 2.5, "sat_fat": 0.5,
        "trans_fat": 0, "chol": 0, "sodium": 0, "carb": 27,
        "fiber": 4, "sugar": 1, "protein": 5,
        "gerd": True, "bs": True,
        "notes": "Absorbs stomach acid; beta-glucan stabilizes blood sugar.",
    },
    "Sweet Potato (½ medium, baked)": {
        "category": "Grains & Starches",
        "serving": "½ medium baked", "cal": 90, "fat": 0.1, "sat_fat": 0,
        "trans_fat": 0, "chol": 0, "sodium": 36, "carb": 21,
        "fiber": 3.3, "sugar": 4.4, "protein": 2,
        "gerd": True, "bs": True,
        "notes": "Low GI; rich in beta-carotene and potassium.",
    },
    "Whole Wheat Bread (1 slice)": {
        "category": "Grains & Starches",
        "serving": "1 slice", "cal": 81, "fat": 1.1, "sat_fat": 0.2,
        "trans_fat": 0, "chol": 0, "sodium": 146, "carb": 15,
        "fiber": 1.9, "sugar": 1.4, "protein": 4,
        "gerd": True, "bs": True,
        "notes": "Choose 100% whole wheat; avoid white bread.",
    },

    # ── Vegetables ──
    "Broccoli, Steamed (1 cup)": {
        "category": "Vegetables",
        "serving": "1 cup", "cal": 55, "fat": 0.6, "sat_fat": 0.1,
        "trans_fat": 0, "chol": 0, "sodium": 64, "carb": 11,
        "fiber": 5.1, "sugar": 2.6, "protein": 3.7,
        "gerd": True, "bs": True,
        "notes": "Alkaline vegetable; high fiber for blood sugar.",
    },
    "Spinach, Raw (2 cups)": {
        "category": "Vegetables",
        "serving": "2 cups", "cal": 14, "fat": 0.2, "sat_fat": 0,
        "trans_fat": 0, "chol": 0, "sodium": 48, "carb": 2.2,
        "fiber": 1.4, "sugar": 0.2, "protein": 1.8,
        "gerd": True, "bs": True,
        "notes": "Alkaline; very low calorie and carb.",
    },
    "Zucchini, Sliced (1 cup)": {
        "category": "Vegetables",
        "serving": "1 cup", "cal": 20, "fat": 0.4, "sat_fat": 0.1,
        "trans_fat": 0, "chol": 0, "sodium": 10, "carb": 3.5,
        "fiber": 1.2, "sugar": 2.7, "protein": 1.5,
        "gerd": True, "bs": True,
        "notes": "Low-acid; excellent for GERD.",
    },
    "Cucumber, Sliced (1 cup)": {
        "category": "Vegetables",
        "serving": "1 cup", "cal": 16, "fat": 0.1, "sat_fat": 0,
        "trans_fat": 0, "chol": 0, "sodium": 2, "carb": 3.8,
        "fiber": 0.5, "sugar": 1.8, "protein": 0.7,
        "gerd": True, "bs": True,
        "notes": "Hydrating; very alkaline.",
    },
    "Green Beans, Steamed (1 cup)": {
        "category": "Vegetables",
        "serving": "1 cup", "cal": 44, "fat": 0.4, "sat_fat": 0.1,
        "trans_fat": 0, "chol": 0, "sodium": 1, "carb": 10,
        "fiber": 4, "sugar": 4.3, "protein": 2.4,
        "gerd": True, "bs": True,
        "notes": "Non-acidic; high fiber, low GI.",
    },
    "Asparagus, Roasted (1 cup)": {
        "category": "Vegetables",
        "serving": "1 cup", "cal": 40, "fat": 0.4, "sat_fat": 0.1,
        "trans_fat": 0, "chol": 0, "sodium": 3, "carb": 7.4,
        "fiber": 3.6, "sugar": 2.5, "protein": 4.3,
        "gerd": True, "bs": True,
        "notes": "Alkaline; prebiotic fiber supports gut health.",
    },
    "Carrots, Raw (1 medium)": {
        "category": "Vegetables",
        "serving": "1 medium", "cal": 25, "fat": 0.1, "sat_fat": 0,
        "trans_fat": 0, "chol": 0, "sodium": 42, "carb": 6,
        "fiber": 1.7, "sugar": 2.9, "protein": 0.6,
        "gerd": True, "bs": True,
        "notes": "Low-acid; moderate natural sugar but high fiber.",
    },

    # ── Fruits ──
    "Banana (1 medium)": {
        "category": "Fruits",
        "serving": "1 medium", "cal": 105, "fat": 0.4, "sat_fat": 0.1,
        "trans_far": 0, "chol": 0, "sodium": 1, "carb": 27,
        "fiber": 3.1, "sugar": 14, "protein": 1.3,
        "gerd": True, "bs": False,
        "notes": "GERD-safe; higher sugar—limit to ½ banana for blood sugar.",
    },
    "Melon, Cantaloupe (1 cup)": {
        "category": "Fruits",
        "serving": "1 cup diced", "cal": 60, "fat": 0.3, "sat_fat": 0.1,
        "trans_fat": 0, "chol": 0, "sodium": 29, "carb": 14,
        "fiber": 1.4, "sugar": 13, "protein": 1.5,
        "gerd": True, "bs": False,
        "notes": "Low-acid fruit; moderate GI—enjoy in smaller portions.",
    },
    "Apple (1 small, no skin)": {
        "category": "Fruits",
        "serving": "1 small", "cal": 55, "fat": 0.2, "sat_fat": 0,
        "trans_fat": 0, "chol": 0, "sodium": 0, "carb": 14,
        "fiber": 1.8, "sugar": 11, "protein": 0.3,
        "gerd": True, "bs": True,
        "notes": "Peeled apple is GERD-friendly; skin adds fiber.",
    },
    "Blueberries (½ cup)": {
        "category": "Fruits",
        "serving": "½ cup", "cal": 42, "fat": 0.2, "sat_fat": 0,
        "trans_fat": 0, "chol": 0, "sodium": 0, "carb": 11,
        "fiber": 1.8, "sugar": 7.4, "protein": 0.5,
        "gerd": True, "bs": True,
        "notes": "Low GI berry; antioxidant-rich.",
    },
    "Pear (1 medium, peeled)": {
        "category": "Fruits",
        "serving": "1 medium", "cal": 96, "fat": 0.2, "sat_fat": 0,
        "trans_fat": 0, "chol": 0, "sodium": 2, "carb": 26,
        "fiber": 4.3, "sugar": 16, "protein": 0.6,
        "gerd": True, "bs": True,
        "notes": "Peeled is gentler on GERD; fiber slows sugar absorption.",
    },

    # ── Dairy & Alternatives ──
    "Low-Fat Greek Yogurt (½ cup)": {
        "category": "Dairy & Alternatives",
        "serving": "½ cup", "cal": 73, "fat": 0.4, "sat_fat": 0.3,
        "trans_fat": 0, "chol": 4, "sodium": 36, "carb": 5,
        "fiber": 0, "sugar": 5, "protein": 12,
        "gerd": True, "bs": True,
        "notes": "Non-fat or low-fat only; full-fat may worsen GERD.",
    },
    "Almond Milk, Unsweetened (1 cup)": {
        "category": "Dairy & Alternatives",
        "serving": "1 cup", "cal": 39, "fat": 2.9, "sat_fat": 0.2,
        "trans_fat": 0, "chol": 0, "sodium": 186, "carb": 3.4,
        "fiber": 0.5, "sugar": 0, "protein": 1,
        "gerd": True, "bs": True,
        "notes": "Alkaline; helps neutralize stomach acid.",
    },
    "Low-Fat Cottage Cheese (½ cup)": {
        "category": "Dairy & Alternatives",
        "serving": "½ cup", "cal": 90, "fat": 1.3, "sat_fat": 0.6,
        "trans_fat": 0, "chol": 9, "sodium": 360, "carb": 5,
        "fiber": 0, "sugar": 4, "protein": 14,
        "gerd": True, "bs": True,
        "notes": "High protein, low acid—great GERD option.",
    },

    # ── Healthy Fats ──
    "Avocado (¼ medium)": {
        "category": "Healthy Fats",
        "serving": "¼ medium", "cal": 80, "fat": 7, "sat_fat": 1,
        "trans_fat": 0, "chol": 0, "sodium": 4, "carb": 4,
        "fiber": 3.4, "sugar": 0.2, "protein": 1,
        "gerd": True, "bs": True,
        "notes": "Healthy monounsaturated fat; use small portions.",
    },
    "Olive Oil (1 tsp)": {
        "category": "Healthy Fats",
        "serving": "1 tsp", "cal": 40, "fat": 4.5, "sat_fat": 0.6,
        "trans_fat": 0, "chol": 0, "sodium": 0, "carb": 0,
        "fiber": 0, "sugar": 0, "protein": 0,
        "gerd": True, "bs": True,
        "notes": "Anti-inflammatory; avoid large amounts which slow digestion.",
    },
    "Walnuts (1 oz)": {
        "category": "Healthy Fats",
        "serving": "1 oz (~14 halves)", "cal": 185, "fat": 18, "sat_fat": 1.7,
        "trans_fat": 0, "chol": 0, "sodium": 1, "carb": 4,
        "fiber": 1.9, "sugar": 0.7, "protein": 4.3,
        "gerd": True, "bs": True,
        "notes": "Omega-3s; small portions—high fat can trigger GERD.",
    },
    "Chia Seeds (1 tbsp)": {
        "category": "Healthy Fats",
        "serving": "1 tbsp", "cal": 60, "fat": 3.8, "sat_fat": 0.4,
        "trans_fat": 0, "chol": 0, "sodium": 2, "carb": 5,
        "fiber": 4, "sugar": 0, "protein": 2,
        "gerd": True, "bs": True,
        "notes": "Gel-forming fiber; excellent for blood sugar control.",
    },

    # ── Soups & Extras ──
    "Low-Sodium Chicken Broth (1 cup)": {
        "category": "Extras",
        "serving": "1 cup", "cal": 15, "fat": 0.5, "sat_fat": 0.1,
        "trans_fat": 0, "chol": 1, "sodium": 72, "carb": 1.4,
        "fiber": 0, "sugar": 0.5, "protein": 1.8,
        "gerd": True, "bs": True,
        "notes": "Base for soups; low-sodium versions preferred.",
    },
    "Hummus (2 tbsp)": {
        "category": "Extras",
        "serving": "2 tbsp", "cal": 70, "fat": 5, "sat_fat": 0.7,
        "trans_fat": 0, "chol": 0, "sodium": 130, "carb": 6,
        "fiber": 2, "sugar": 0.5, "protein": 2,
        "gerd": True, "bs": True,
        "notes": "Avoid garlic-heavy varieties; plain is GERD-safer.",
    },
    "Honey (1 tsp)": {
        "category": "Extras",
        "serving": "1 tsp", "cal": 21, "fat": 0, "sat_fat": 0,
        "trans_fat": 0, "chol": 0, "sodium": 0, "carb": 5.7,
        "fiber": 0, "sugar": 5.5, "protein": 0.1,
        "gerd": True, "bs": False,
        "notes": "May coat esophagus; use sparingly due to sugar content.",
    },
}

CATEGORIES = sorted(set(f["category"] for f in FOODS.values()))

# ─── Daily Value Reference (FDA 2020) ────────────────────────────────────────
DV = {
    "fat": 78, "sat_fat": 20, "chol": 300, "sodium": 2300,
    "carb": 275, "fiber": 28, "sugar": 50, "protein": 50,
}


def dv_pct(nutrient, amount):
    if DV.get(nutrient, 0) == 0:
        return 0
    return round((amount / DV[nutrient]) * 100)


def render_nutrition_label(totals, num_items):
    """Render an FDA-style nutrition facts label as HTML."""
    fat_pct   = dv_pct("fat",     totals["fat"])
    sf_pct    = dv_pct("sat_fat", totals["sat_fat"])
    chol_pct  = dv_pct("chol",   totals["chol"])
    sod_pct   = dv_pct("sodium",  totals["sodium"])
    carb_pct  = dv_pct("carb",   totals["carb"])
    fib_pct   = dv_pct("fiber",  totals["fiber"])
    sug_pct   = dv_pct("sugar",  totals["sugar"])
    pro_pct   = dv_pct("protein",totals["protein"])

    html = f"""
    <div class="nutrition-label">
      <h2>Nutrition Facts</h2>
      <div class="servings-line">{num_items} food item(s) combined &nbsp;|&nbsp; 1 meal</div>
      <div class="calories-row">
        <div>
          <div class="label">Calories</div>
        </div>
        <div class="value">{totals['cal']}</div>
      </div>
      <div class="dv-note" style="text-align:right;font-weight:600;">% Daily Value*</div>

      <div class="nutrient-row">
        <div><span class="bold">Total Fat</span> {totals['fat']:.1f}g</div>
        <div class="bold">{fat_pct}%</div>
      </div>
      <div class="nutrient-row">
        <div class="indent">Saturated Fat {totals['sat_fat']:.1f}g</div>
        <div>{sf_pct}%</div>
      </div>
      <div class="nutrient-row">
        <div class="indent"><em>Trans</em> Fat {totals['trans_fat']:.1f}g</div>
        <div></div>
      </div>
      <div class="nutrient-row">
        <div><span class="bold">Cholesterol</span> {totals['chol']:.0f}mg</div>
        <div class="bold">{chol_pct}%</div>
      </div>
      <div class="nutrient-row thick">
        <div><span class="bold">Sodium</span> {totals['sodium']:.0f}mg</div>
        <div class="bold">{sod_pct}%</div>
      </div>
      <div class="nutrient-row">
        <div><span class="bold">Total Carbohydrate</span> {totals['carb']:.1f}g</div>
        <div class="bold">{carb_pct}%</div>
      </div>
      <div class="nutrient-row">
        <div class="indent">Dietary Fiber {totals['fiber']:.1f}g</div>
        <div>{fib_pct}%</div>
      </div>
      <div class="nutrient-row thick">
        <div class="indent">Total Sugars {totals['sugar']:.1f}g</div>
        <div>{sug_pct}%</div>
      </div>
      <div class="nutrient-row thick">
        <div><span class="bold">Protein</span> {totals['protein']:.1f}g</div>
        <div class="bold">{pro_pct}%</div>
      </div>

      <div class="footnote">
        * The % Daily Value (DV) tells you how much a nutrient in a serving
        of food contributes to a daily diet. 2,000 calories a day is used
        for general nutrition advice.<br><br>
        🟢 = GERD Friendly &nbsp; 🟡 = Blood Sugar Friendly &nbsp; 💚 = Both
      </div>
    </div>
    """
    return html


# ─── App Layout ──────────────────────────────────────────────────────────────
st.markdown("""
<div class="app-header">
  <h1>🥗 GERD & Blood Sugar Friendly Meal Builder</h1>
  <p>Build balanced meals that support digestive health and stable blood sugar levels.</p>
</div>
""", unsafe_allow_html=True)

# ── Sidebar: Filters ──────────────────────────────────────────────────────────
with st.sidebar:
    st.markdown("### 🔎 Filter Foods")
    show_gerd = st.toggle("🟢 GERD Friendly Only", value=False)
    show_bs   = st.toggle("🟡 Blood Sugar Friendly Only", value=False)
    st.markdown("---")
    st.markdown("### 📂 Category")
    selected_cats = []
    for cat in CATEGORIES:
        if st.checkbox(cat, value=True, key=f"cat_{cat}"):
            selected_cats.append(cat)
    st.markdown("---")
    st.markdown("""
**🚫 Foods to Always Avoid with GERD:**
- Tomato-based sauces
- Citrus fruits & juices
- Chocolate & peppermint
- Fried & high-fat foods
- Carbonated drinks
- Coffee & alcohol
- Garlic & onion (raw)
- Spicy foods
""")
    st.markdown("""
**🚫 Foods to Limit for Blood Sugar:**
- White bread & rice
- Sugary drinks & juices
- Candy & pastries
- High-GI fruits (watermelon, dates)
- Processed breakfast cereals
""")

# ── Main columns ──────────────────────────────────────────────────────────────
col_left, col_right = st.columns([3, 2], gap="large")

with col_left:
    st.markdown("### 🍽️ Choose Your Foods")

    # Filter foods
    filtered = {
        name: data for name, data in FOODS.items()
        if data["category"] in selected_cats
        and (not show_gerd or data["gerd"])
        and (not show_bs   or data["bs"])
    }

    if not filtered:
        st.warning("No foods match your current filters. Try adjusting the sidebar options.")
    else:
        # Group by category
        grouped: dict[str, list] = {}
        for name, data in filtered.items():
            grouped.setdefault(data["category"], []).append(name)

        # Multiselect per category
        all_selected: list[str] = []
        for cat, items in grouped.items():
            st.markdown(f'<div class="section-header">{cat}</div>', unsafe_allow_html=True)
            chosen = st.multiselect(
                label=cat,
                options=items,
                key=f"ms_{cat}",
                label_visibility="collapsed",
                placeholder=f"Add {cat.lower()}…",
            )
            all_selected.extend(chosen)

            # Show food cards for chosen items
            for name in chosen:
                d = FOODS[name]
                gerd_tag = '🟢 GERD Safe' if d["gerd"] else '🔴 GERD Caution'
                bs_tag   = '🟡 BS Friendly' if d["bs"] else '🟠 BS Caution'
                tag_cls_g = "tag-gerd" if d["gerd"] else "tag"
                tag_cls_b = "tag-bs" if d["bs"] else "tag"
                st.markdown(f"""
                <div class="food-card">
                  <strong>{name}</strong><br/>
                  <span class="tag {tag_cls_g}">{gerd_tag}</span>
                  <span class="tag {tag_cls_b}">{bs_tag}</span><br/>
                  <small style="color:#666;margin-top:4px;display:block;">
                    📏 {d['serving']} &nbsp;|&nbsp;
                    🔥 {d['cal']} kcal &nbsp;|&nbsp;
                    💪 {d['protein']}g protein &nbsp;|&nbsp;
                    🌾 {d['carb']}g carbs
                  </small>
                  <small style="color:#888;font-style:italic;margin-top:2px;display:block;">
                    ℹ️ {d['notes']}
                  </small>
                </div>
                """, unsafe_allow_html=True)

# ── Right column: Nutrition Summary ──────────────────────────────────────────
with col_right:
    st.markdown("### 📊 Meal Nutrition Summary")

    if not all_selected:
        st.info("👈 Select foods from the left panel to build your meal and see nutrition facts.")
    else:
        # Aggregate totals
        totals = {k: 0.0 for k in ["cal","fat","sat_fat","trans_fat","chol","sodium","carb","fiber","sugar","protein"]}
        for name in all_selected:
            d = FOODS[name]
            for k in totals:
                totals[k] += d.get(k, 0)
        totals = {k: round(v, 1) for k, v in totals.items()}

        # Selected foods chips
        chips = "".join(f'<span class="selected-chip">{n}</span>' for n in all_selected)
        st.markdown(f'<div style="margin-bottom:1rem;">{chips}</div>', unsafe_allow_html=True)

        # Nutrition label
        st.markdown(render_nutrition_label(totals, len(all_selected)), unsafe_allow_html=True)

        # Meal Assessment
        st.markdown("---")
        st.markdown("### 🩺 Meal Assessment")

        gerd_issues  = [n for n in all_selected if not FOODS[n]["gerd"]]
        bs_issues    = [n for n in all_selected if not FOODS[n]["bs"]]

        if gerd_issues:
            st.markdown(f"""
            <div class="warning-box">
              ⚠️ <strong>GERD Caution:</strong> {', '.join(gerd_issues)}<br/>
              Consider substituting these with gentler alternatives.
            </div>
            """, unsafe_allow_html=True)
        else:
            st.markdown('<div class="tip-box">✅ All selected foods are GERD-friendly!</div>', unsafe_allow_html=True)

        if bs_issues:
            st.markdown(f"""
            <div class="warning-box">
              ⚠️ <strong>Blood Sugar Caution:</strong> {', '.join(bs_issues)}<br/>
              Pair these with fiber or protein to blunt the glycemic response.
            </div>
            """, unsafe_allow_html=True)
        else:
            st.markdown('<div class="tip-box">✅ All selected foods are blood sugar–friendly!</div>', unsafe_allow_html=True)

        # Quick macros bar chart
        st.markdown("### 📈 Macronutrient Breakdown")
        macro_data = {
            "Protein (g)":    totals["protein"],
            "Carbs (g)":      totals["carb"],
            "Fat (g)":        totals["fat"],
            "Fiber (g)":      totals["fiber"],
        }
        st.bar_chart(macro_data)

        # Calorie guidance
        st.markdown("### 🎯 Calorie Context")
        cal_pct = round((totals["cal"] / 2000) * 100)
        col_a, col_b, col_c = st.columns(3)
        col_a.metric("Total Calories", f"{totals['cal']} kcal")
        col_b.metric("% of 2000-cal/day", f"{cal_pct}%")
        col_c.metric("Protein g", f"{totals['protein']}g")

        if totals["cal"] < 300:
            st.caption("🔵 Light snack / side — consider adding a protein source.")
        elif totals["cal"] < 600:
            st.caption("🟢 Good size for a light meal.")
        elif totals["cal"] < 900:
            st.caption("🟡 Moderate meal — appropriate for most adults.")
        else:
            st.caption("🟠 Large meal — consider splitting into two servings.")

# ─── Footer ──────────────────────────────────────────────────────────────────
st.markdown("---")
st.caption(
    "⚕️ This tool is for educational purposes only and does not constitute medical advice. "
    "Always consult your physician or registered dietitian for personalized guidance on GERD, "
    "diabetes, or other health conditions."
)
