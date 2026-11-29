"""Rule-based analysis of Tamil / Tanglish / English complaint text."""
import re

# Order matters: first match wins (drainage before water, streetlight before road).
CATEGORIES = [
    ("Drainage", "Sanitation", r"drainage|sewage|\bdrain|saakkadai|sakkadai|சாக்கடை"),
    ("Streetlight", "Electrical", r"street\s*light|\blight|vilakku|விளக்கு"),
    ("Garbage Collection", "Sanitation", r"garbage|trash|waste|kuppai|குப்பை"),
    ("Road Damage", "Public Works", r"\broad|pothole|kuzhi|சாலை|ரோட்|பள்ளம்"),
    ("Water Supply", "Water Board", r"water|thanni|tanni|தண்ணீர்|தண்ணி|குடிநீர்"),
]
BASE = {
    "Garbage Collection": "Garbage not collected",
    "Road Damage": "Road damage reported",
    "Water Supply": "Water supply problem reported",
    "Drainage": "Drainage or sewage problem reported",
    "Streetlight": "Streetlight not working",
}
SMELL = r"smell|stink|naaththam|naatram|நாற்றம்"
HAZARD = SMELL + r"|danger|accident|overflow|urgent|fire|live wire"

NUMBERS = {
    **dict(zip("one two three four five six seven eight nine ten".split(), range(1, 11))),
    "onnu": 1, "oru": 1, "rendu": 2, "moonu": 3, "munu": 3, "naalu": 4, "anju": 5,
    "aaru": 6, "ezhu": 7, "ettu": 8, "onbadhu": 9, "pathu": 10,
    "ஒன்று": 1, "ஒரு": 1, "இரண்டு": 2, "மூன்று": 3, "நான்கு": 4, "ஐந்து": 5,
    "ரெண்டு": 2, "மூணு": 3, "நாலு": 4, "அஞ்சு": 5,  # spoken forms
    "ஆறு": 6, "ஏழு": 7, "எட்டு": 8, "ஒன்பது": 9, "பத்து": 10,
}
DURATION = re.compile(
    r"(?<![A-Za-z])(\d+|" + "|".join(sorted(NUMBERS, key=len, reverse=True)) + r")\s*"
    r"(days?|naalaa|naala|naal|naatkal|நாட்கள|நாள|weeks?|vaaram|வாரம|வார)",
    re.IGNORECASE,
)
LOCATION = [
    re.compile(r"\b(?i:at|near|in)\s+([A-Z][a-z]+(?:\s+[A-Z][a-z]+)*)"),
    re.compile(r"\b((?:[A-Z][a-z]+\s+)+(?:Street|Road|Nagar|Colony|Avenue|Lane))\b"),
]


def _duration(text):
    m = DURATION.search(text)
    if not m:
        return None, 0
    n = int(m[1]) if m[1].isdigit() else NUMBERS[m[1].lower()]
    week = m[2].lower().startswith(("week", "vaaram", "வார"))
    unit = "week" if week else "day"
    return f"{n} {unit}{'' if n == 1 else 's'}", n * (7 if week else 1)


# Dictation capitalises freely: "in Our Area" or "Enga Street" is not a place.
VAGUE = re.compile(r"(?i)(?:my|our|your|their|the|this|that|enga|engal)\b")


def _location(text):
    for pat in LOCATION:
        m = pat.search(text)
        if m and not VAGUE.match(m[1]):
            return m[1]
    return None


def analyze(text: str) -> dict:
    low = text.lower()
    category, department = "Other", "General Administration"
    for cat, dept, pat in CATEGORIES:
        if re.search(pat, low):
            category, department = cat, dept
            break
    duration, days = _duration(text)
    location = _location(text)
    hazard = bool(re.search(HAZARD, low))
    if category == "Other":
        desc = text
    else:
        desc = BASE[category] + (f" for {duration}" if duration else "")
        if hazard:
            desc += "; foul smell reported." if re.search(SMELL, low) else "; hazard reported."
        else:
            desc += "."
    return {
        "category": category,
        "department": department,
        "duration": duration,
        "location": location,
        "priority": "High" if days >= 3 or hazard else "Normal",
        "normalised_description": desc,
        "missing_fields": ["location"] if location is None else [],  # duration is optional
    }
