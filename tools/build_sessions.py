"""Writes the eight session files from the client's Session-1-8.docx.

This is the canonical builder for the completed Grade 4 curriculum. Every
story sentence, comprehension question, answer, vocabulary meaning and
translation is transcribed from the authorised source document. The only
app-written text is the short navigation copy that the app itself needs
(for example, the introduction above a game board), and the distractor
options that turn a supplied answer into a multiple-choice card.

The builder verifies three things before it writes anything:

* the pages of each story join back to the exact source paragraph;
* every word a learner can tap has a Word Help entry;
* every multiple-choice answer points at a real option.

Run: python tools\\build_sessions.py
"""
import json
import os
import re

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(ROOT, "assets", "sessions")
os.makedirs(OUT, exist_ok=True)

TOKEN = re.compile(r"[A-Za-z]+(?:'[A-Za-z]+)*")

BASE_HELP = {
    "a": "a word we use before one thing",
    "about": "on the subject of",
    "all": "every one",
    "an": "a word we use before a vowel sound",
    "and": "a word that joins two things",
    "arranged": "put things in order",
    "as": "together in the role of",
    "asked": "said a question or made a request",
    "assisted": "helped someone",
    "at": "in a place or at a time",
    "bags": "containers for carrying things",
    "barangay": "a small community or its local office",
    "because": "for the reason that",
    "began": "started",
    "better": "of higher quality; improved",
    "big": "large",
    "bright": "full of light",
    "busy": "having a lot to do",
    "can": "is able to",
    "care": "looking after someone or something",
    "carried": "held and moved something",
    "cars": "road vehicles",
    "child": "a young person",
    "children": "young people",
    "church": "a building where people worship",
    "class": "a group of learners taught together",
    "clean": "free from dirt",
    "clue": "information that helps you understand or solve something",
    "collected": "gathered things together",
    "come": "move towards",
    "community": "people living in the same area",
    "conditions": "the way things are at a particular time",
    "confused": "unsure or unable to understand",
    "contribute": "give or do something to help",
    "cooperation": "working together to reach a goal",
    "day": "a period of 24 hours",
    "did": "did or completed",
    "discover": "find out something new",
    "do": "to perform an action",
    "each": "every one",
    "elderly": "an older person",
    "explained": "made something easier to understand",
    "felt": "knew in the body or the heart",
    "floor": "the flat ground inside a room",
    "folks": "people",
    "for": "because of; intended to help",
    "friends": "people you know and like",
    "garden": "a place where plants grow",
    "gate": "a door that closes off a place",
    "gave": "handed something to someone",
    "get": "understand or receive",
    "glad": "happy",
    "go": "move from one place to another",
    "good": "kind, right or of high quality",
    "got": "received or obtained",
    "grow": "become bigger",
    "guided": "showed someone where to go",
    "had": "owned or experienced in the past",
    "hall": "a large room or building",
    "he": "that boy or man",
    "heard": "listened to sounds",
    "help": "do something for someone",
    "helped": "gave help",
    "her": "belonging to or about a girl or woman",
    "him": "that boy or man",
    "home": "the place where a family lives",
    "house": "a building where people live",
    "household": "relating to a home and its daily tasks",
    "hugged": "held someone closely with love",
    "i": "the person speaking",
    "in": "inside or within",
    "is": "a form of the word be",
    "it": "the thing being talked about",
    "job": "a piece of work",
    "keep": "continue to have or do",
    "keeps": "makes something stay safe or in good condition",
    "kid": "a child",
    "kids": "children",
    "kindness": "being caring and helpful",
    "knew": "understood or was sure",
    "learned": "found out or understood something new",
    "let": "allow",
    "line": "a row of words or a mark",
    "look": "turn your eyes to see",
    "looked": "used the eyes to see",
    "lot": "a large amount",
    "made": "created or caused",
    "maintain": "take care of something so it stays in good condition",
    "make": "create or cause",
    "man": "an adult male person",
    "many": "a large number of",
    "me": "the person speaking",
    "memories": "things remembered from the past",
    "mom": "a child's mother",
    "more": "a larger amount",
    "morning": "the early part of the day",
    "near": "close to",
    "neat": "clean and in order",
    "need": "must have",
    "next": "coming after this one",
    "no": "not any",
    "not": "a word that says something is untrue",
    "notes": "short written records",
    "of": "belonging to or about",
    "old": "having lived or existed for many years",
    "on": "touching the surface of",
    "once": "one time",
    "one": "the number 1",
    "open": "not shut",
    "organized": "arranged things in order",
    "our": "belonging to us",
    "outside": "not inside",
    "paragraph": "a group of sentences about one main idea",
    "part": "a piece of something",
    "participated": "took part in an activity",
    "path": "a way or track to walk on",
    "pedestrian": "a person walking along a road or path",
    "photographs": "pictures taken with a camera",
    "picks": "choices",
    "pictures": "images or photographs",
    "place": "a spot or position",
    "plants": "living things that grow in the ground",
    "plates": "flat round dishes for food",
    "please": "a polite word used when asking",
    "politely": "in a respectful way",
    "pulled": "moved something towards you",
    "put": "placed something somewhere",
    "quietly": "without making much noise",
    "ran": "moved quickly on foot",
    "read": "looked at words and understood them",
    "ready": "prepared for something",
    "regularly": "at repeated or planned times",
    "respect": "treating others with care",
    "responsibility": "a task or duty that someone should do",
    "road": "a hard way for cars and people to travel",
    "safe": "not in danger",
    "safer": "less likely to cause harm",
    "sacks": "large bags",
    "said": "spoke words",
    "sat": "rested on a seat",
    "saw": "used the eyes to see",
    "school": "a place where children learn",
    "seat": "a place to sit",
    "seedlings": "young plants",
    "set": "put in place or prepared",
    "shared": "gave part of something to others",
    "she": "that girl or woman",
    "show": "let others see",
    "showed": "let someone see",
    "shown": "let someone see",
    "slippery": "easy to slide on",
    "slow": "not fast",
    "smiled": "showed happiness with the face",
    "soil": "the top layer of earth where plants grow",
    "soon": "in a short time",
    "still": "without moving or making noise",
    "story": "a report of events, real or made up",
    "suggested": "offered an idea or plan",
    "sunday": "the day of the week after Saturday",
    "sunny": "bright with sunlight",
    "supplies": "materials or items needed for a task",
    "swept": "cleaned by brushing",
    "table": "a flat piece of furniture with legs",
    "take": "pick up or hold",
    "tales": "stories",
    "talk": "speak",
    "team": "people working together",
    "thank": "say that you are grateful",
    "that": "the one being talked about",
    "the": "a word used before a known thing",
    "their": "belonging to them",
    "them": "those people or things",
    "then": "at that time; next",
    "they": "those people",
    "time": "the passing of moments; an occasion",
    "tired": "needing rest",
    "to": "towards, or used before a verb",
    "together": "with each other",
    "took": "picked up or carried",
    "tools": "things used to do work",
    "town": "a place where people live and work",
    "tradition": "a custom passed from one generation to another",
    "trash": "things thrown away",
    "two": "the number 2",
    "unfamiliar": "not known or recognized",
    "until": "up to the time that",
    "up": "towards a higher place",
    "us": "the person speaking and others",
    "visitor": "someone who comes to a place",
    "walked": "moved on foot",
    "want": "wish to have or do",
    "was": "a form of the word be, in the past",
    "watch": "look carefully",
    "water": "the clear liquid plants and people need",
    "watered": "gave water to plants",
    "way": "a path or method",
    "we": "the speaker and others",
    "weeds": "plants growing where they are not wanted",
    "week": "a period of seven days",
    "went": "moved to another place",
    "were": "a form of the word be, in the past",
    "what": "a word used to ask about something",
    "when": "at the time that",
    "will": "a word that shows something is going to happen",
    "with": "together with",
    "woke": "stopped sleeping",
    "word": "a single unit of language",
    "words": "units of language",
    "work": "a job or effort",
    "worked": "did a job or effort",
    "you": "the person being spoken to",
}

NAMES = {
    "andrei": "the name of a boy in the story",
    "andrey": "the name of a boy in the story",
    "ayerah": "the name of a girl in the story",
    "cassandra": "the name of a girl in the story",
    "christian": "the name of a boy in the story",
    "clarence": "the name of a boy in the story",
    "danilo": "the name of a boy in the story",
    "elizabeth": "the name of a girl in the story",
    "elvin": "the name of a boy in the story",
    "eric": "the name of a boy in the story",
    "frank": "the name of a boy in the story",
    "gleen": "the second name of Maria",
    "hanna": "the name of a girl in the story",
    "irish": "the first name of Irish May",
    "ivan": "the name of a boy in the story",
    "jazzriel": "the name of a child in the story",
    "jean": "a name in the story",
    "jed": "the name of a boy in the story",
    "jessie": "the name of a child in the story",
    "jheffe": "the name of a boy in the story",
    "jhelibeth": "the name of a girl in the story",
    "jio": "the name of a boy in the story",
    "john": "the name of a boy in the story",
    "jomel": "the name of a boy in the story",
    "joyful": "the name of a child in the story",
    "jr": "short for Junior, used after a name",
    "katelyn": "the name of a girl in the story",
    "kyrie": "the name of a child in the story",
    "laica": "the name of a girl in the story",
    "larissa": "the second name of Hanna",
    "lj": "the first part of the name LJ Matt",
    "love": "the second name of Jheffe",
    "marco": "the second name of John",
    "maria": "the name of a girl in the story",
    "marian": "the first name of Marian Jean",
    "mark": "the name of a boy in the story",
    "matt": "the second part of the name LJ Matt",
    "may": "the second name of Irish",
    "meldred": "the name of a boy in the story",
    "nick": "the name of a boy in the story",
    "reonah": "the name of a girl in the story",
    "riane": "the second name of Jed",
    "rianne": "the second name of Jed",
    "ricks": "the first part of the name Ricks John",
    "rigie": "the name of a girl in the story",
    "roy": "the name of a boy in the story",
    "russel": "the second name of Mark",
    "sweet": "the name of a girl in the story",
    "thristan": "the name of a boy in the story",
    "trexie": "the name of a child in the story",
}


def mc(id, skill, prompt, choices, answer, explanation, hint="", sentence=""):
    return {
        "id": id,
        "type": "multiple_choice",
        "skill": skill,
        "prompt": prompt,
        "choices": choices,
        "answer": answer,
        "hint": hint,
        "explanation": explanation,
        "sentence": sentence,
    }


def pair(prompt, options, answer, explanation):
    return {
        "prompt": prompt,
        "options": options,
        "answer": answer,
        "explanation": explanation,
    }


def match(id, skill, prompt, hint, explanation, pairs):
    return {
        "id": id,
        "type": "match",
        "skill": skill,
        "prompt": prompt,
        "hint": hint,
        "explanation": explanation,
        "match_pairs": pairs,
    }


def ordering(id, skill, prompt, hint, explanation, items):
    return {
        "id": id,
        "type": "ordering",
        "skill": skill,
        "prompt": prompt,
        "hint": hint,
        "explanation": explanation,
        "items": items,
    }


def sentence_order(id, skill, prompt, hint, explanation, items):
    return {
        "id": id,
        "type": "sentence_order",
        "skill": skill,
        "prompt": prompt,
        "hint": hint,
        "explanation": explanation,
        "items": items,
    }


def complete(id, skill, prompt, sentence, choices, answer, hint, explanation):
    return {
        "id": id,
        "type": "complete_sentence",
        "skill": skill,
        "prompt": prompt,
        "sentence": sentence,
        "choices": choices,
        "answer": answer,
        "hint": hint,
        "explanation": explanation,
    }


def vocab(word, meaning, filipino, cebuano, example):
    return {
        "word": word,
        "meaning": meaning,
        "filipino": filipino,
        "cebuano": cebuano,
        "example": example,
    }


def check(condition, message):
    if not condition:
        raise SystemExit(message)


def word_help(pages, vocabulary):
    text = " ".join(p["text"] for p in pages)
    help_map = dict(BASE_HELP)
    help_map.update(NAMES)
    for v in vocabulary:
        help_map[v["word"].lower()] = v["meaning"]
    tokens = []
    for m in TOKEN.finditer(text):
        token = m.group(0).lower()
        if token not in tokens:
            tokens.append(token)
    missing = [t for t in tokens if t not in help_map]
    check(not missing, f"Word Help is missing: {missing}")
    return {t: help_map[t] for t in sorted(tokens)}


def page(text, illustration):
    return {"text": text, "illustration": illustration}


def write_session(n, data):
    pages = data["pages"]
    source = data.pop("_source_story")
    check(
        " ".join(p["text"] for p in pages) == source,
        f"session {n}: the pages do not join back to the source story",
    )
    for q in data["explore_questions"]:
        check(
            0 <= q["answer"] < len(q["choices"]),
            f"session {n}: {q['id']} has no valid answer",
        )
        check(q["choices"][q["answer"]], f"session {n}: {q['id']} answer is empty")
    for act in data["activities"]:
        if act.get("type") == "multiple_choice" or act.get("type") == "complete_sentence":
            check(
                0 <= act["answer"] < len(act["choices"]),
                f"session {n}: {act['id']} has no valid answer",
            )
        if act.get("type") == "match":
            for p in act["match_pairs"]:
                check(
                    0 <= p["answer"] < len(p["options"]),
                    f"session {n}: match pair has no valid answer",
                )
    data["word_help"] = word_help(pages, data["vocabulary"])
    data.pop("_source_story", None)
    path = os.path.join(OUT, f"session_{n:02d}.json")
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")
    print(f"wrote {path}")


# --------------------------------------------------------------------------
# Session 1 - A Loving Family
# --------------------------------------------------------------------------
S1_STORY = (
    'One sunny morning, Eric and Jessie Jr. woke up and saw that Mom was busy '
    'with household work. "Let us help you," they said. Mom smiled and gave each '
    'child a responsibility. Maria Gleen arranged the clean plates on the table. '
    'Trexie swept the floor until it was clean. Jheffe Love watered the plants '
    'outside. Eric and Jessie Jr. helped each one. Soon the house looked neat and '
    'bright. Mom hugged all of her kids and said, "Thank you. You did a good '
    'job!" The children felt glad. They had shown cooperation because they '
    'worked together as a team.'
)

S1_VOCAB = [
    vocab("arranged", "put things in order", "Inayos", "Gihan-ay",
          "Maria Gleen arranged the clean plates on the table."),
    vocab("watered", "gave water to plants", "Diniligan", "Gibubuan og tubig",
          "Jheffe Love watered the plants outside."),
    vocab("cooperation", "working together to reach a goal", "Pagtutulungan",
          "Pagtinabangay",
          "They had shown cooperation because they worked together as a team."),
    vocab("household", "relating to a home and its daily tasks", "Pambahay",
          "May kalabotan sa panimalay",
          "Eric and Jessie Jr. woke up and saw that Mom was busy with household work."),
    vocab("responsibility", "a task or duty that someone should do",
          "Pananagutan", "Responsibilidad",
          "Mom smiled and gave each child a responsibility."),
]

S1 = {
    "_source_story": S1_STORY,
    "id": 1,
    "session": 1,
    "title": "A Loving Family",
    "location": "The family home",
    "environment": "house",
    "illustration": "house",
    "map_note": "Where helping begins",
    "map_position": {"x": 0.32, "y": 0.055},
    "is_placeholder": False,
    "content_ready": True,
    "content_status": "ready",
    "required_score": 0.8,
    "description": "A family works together to clean their home.",
    "competency": "Identify the main idea and key details; understand words through context and multilingual support; explain how events support the main idea.",
    "competency_chunk": "Identifying the main idea and key details in a short literary text, understanding unfamiliar words through context and multilingual vocabulary support, and explaining how story events support the main idea.",
    "learning_objective": "At the end of the session, learners will be able to identify the main idea of the story, recognize at least three supporting details, explain at least five target vocabulary words using the Word Help feature, and complete the main game in Individual or Partner Mode.",
    "learn_title": "The Main Idea and Key Details",
    "learn_intro": "The main idea is what a story is mostly about. Key details are important pieces of information that help explain the main idea.",
    "learn_body": [
        "For example, if a story describes family members cleaning, arranging things, and watering plants together, the main idea may be that family members help one another.",
    ],
    "designated_game": "main_idea_board",
    "pages": [
        page('One sunny morning, Eric and Jessie Jr. woke up and saw that Mom was busy with household work.', "house"),
        page('"Let us help you," they said. Mom smiled and gave each child a responsibility. Maria Gleen arranged the clean plates on the table. Trexie swept the floor until it was clean.', "house"),
        page('Jheffe Love watered the plants outside. Eric and Jessie Jr. helped each one. Soon the house looked neat and bright. Mom hugged all of her kids and said, "Thank you. You did a good job!"', "house"),
        page('The children felt glad. They had shown cooperation because they worked together as a team.', "house"),
    ],
    "explore_questions": [
        mc("s1_q1", "main_idea", "What is the story mainly about?",
           ["Family members helping one another with household tasks.",
            "The family bought a new house.",
            "The family went to school."],
           0, "Family members helping one another with household tasks."),
        mc("s1_q2", "detail", "Who arranged the plates?",
           ["Maria Gleen", "Eric", "Jheffe Love"],
           0, "Maria Gleen arranged the plates on the table."),
        mc("s1_q3", "detail", "What did Trexie do?",
           ["Trexie swept the floor.",
            "Maria Gleen arranged the plates.",
            "Jheffe Love watered the plants outside."],
           0, "Trexie swept the floor."),
        mc("s1_q4", "detail", "Who watered the plants?",
           ["Jheffe Love", "Eric", "Trexie"],
           0, "Jheffe Love watered the plants outside."),
        mc("s1_q5", "inference", "Why were the family members happy after cleaning?",
           ["They were happy because they worked together and made their home tidy.",
            "Only one person did all the tasks.",
            "Household tasks are never important."],
           0, "They were happy because they worked together and made their home tidy."),
    ],
    "vocabulary": S1_VOCAB,
    "activities": [
        match(
            "s1_sim_main_idea_or_detail", "main_idea",
            "Is this the main idea or a supporting detail?",
            "The main idea is what the whole story is mostly about.",
            "The main idea is what the story is mostly about. The other statements are the details that explain it.",
            [
                pair("The family helped one another.", ["Main idea", "Supporting detail"], 0,
                     "This is the main idea, because every task in the story shows the family helping one another."),
                pair("Trexie swept the floor.", ["Main idea", "Supporting detail"], 1,
                     "This is a supporting detail. It explains how the family helped one another."),
                pair("Maria Gleen arranged the plates.", ["Main idea", "Supporting detail"], 1,
                     "This is a supporting detail. It is one task that shows the family helping one another."),
            ],
        ),
        complete("s1_sim_complete_arranged", "vocabulary",
                 "Choose the word that completes the sentence.",
                 "Maria Gleen ____ the plates on the table.",
                 ["arranged", "watered", "cooperation"], 0,
                 "Which word means put things in order?",
                 "Arranged means put things in order, and the story says Maria Gleen arranged the plates."),
        complete("s1_sim_complete_watered", "vocabulary",
                 "Choose the word that completes the sentence.",
                 "Jheffe Love ____ the plants.",
                 ["watered", "arranged", "responsibility"], 0,
                 "Which word means gave water to plants?",
                 "Watered means gave water to plants."),
        complete("s1_sim_complete_cooperation", "vocabulary",
                 "Choose the word that completes the sentence.",
                 "The family showed ____ by working together.",
                 ["cooperation", "household", "arranged"], 0,
                 "Which word means working together to reach a goal?",
                 "Cooperation means working together to reach a goal."),
        match(
            "s1_sim_explain_the_word", "vocabulary",
            "Match each word with its meaning.",
            "Open Word Help if you are not sure.",
            "Each word was matched with its own meaning.",
            [
                pair("arranged", ["put things in order", "gave water to plants",
                                   "working together to reach a goal"], 0,
                     "Arranged means put things in order."),
                pair("watered", ["a task or duty that someone should do",
                                  "put things in order", "gave water to plants"], 2,
                     "Watered means gave water to plants."),
                pair("cooperation", ["gave water to plants", "put things in order",
                                      "working together to reach a goal"], 2,
                     "Cooperation means working together to reach a goal."),
                pair("household", ["relating to a home and its daily tasks",
                                    "working together to reach a goal",
                                    "a task or duty that someone should do"], 0,
                     "Household means relating to a home and its daily tasks."),
                pair("responsibility", ["put things in order",
                                         "a task or duty that someone should do",
                                         "gave water to plants"], 1,
                     "Responsibility is a task or duty that someone should do."),
            ],
        ),
    ],
    "game_content": {
        "main_idea_board": {
            "title": "Build the Main Idea",
            "intro": "Find the main idea and attach the detail that supports it. Then answer the story questions.",
            "board_label": "Build the Main Idea",
            "ideas": [
                {"id": "idea_house", "text": "The family bought a new house.", "correct": False},
                {"id": "idea_main", "text": "The family helped one another clean their home.", "correct": True},
                {"id": "idea_school", "text": "The family went to school.", "correct": False},
            ],
            "details": [
                {"id": "detail_swept", "text": "Trexie swept the floor.", "correct": True},
                {"id": "detail_swim", "text": "The family went swimming.", "correct": False},
                {"id": "detail_clothes", "text": "The mother bought new clothes.", "correct": False},
            ],
            "questions": [
                {"id": "s1_game_q3", "prompt": "Who arranged the plates?",
                 "choices": ["Eric", "Maria Gleen", "Jheffe Love"], "answer": 1,
                 "skill": "detail",
                 "explanation": "The story says Maria Gleen arranged the plates on the table."},
                {"id": "s1_game_q4", "prompt": "What does cooperation mean?",
                 "choices": ["Working together", "Working alone all the time",
                              "Leaving a task unfinished"], "answer": 0,
                 "skill": "vocabulary",
                 "explanation": "Cooperation means working together to reach a goal."},
                {"id": "s1_game_q5", "prompt": "What lesson can learners get from the story?",
                 "choices": ["Only one person should do all the tasks.",
                              "Helping one another can make tasks easier.",
                              "Household tasks are never important."], "answer": 1,
                 "skill": "inference",
                 "explanation": "Helping one another can make tasks easier, and the family felt happy after they worked together."},
            ],
        }
    },
}

# --------------------------------------------------------------------------
# Session 2 - The Helpful Neighbors
# --------------------------------------------------------------------------
S2_STORY = (
    'One day, Jio saw an elderly man in the community. The man carried two big '
    'bags. He was slow and tired. "Let us help him," said Jio. Mark Russel and '
    'Laica assisted him. They took the bags. Katelyn ran to the gate and got it '
    'open. Andrei set the bags on the table. The man smiled. "Thank you, kids!" '
    'he said. They all felt glad. They had shown kindness to a man near their '
    'home.'
)

S2_VOCAB = [
    vocab("elderly", "an older person", "matanda", "tigulang",
          "Jio saw an elderly man in the community."),
    vocab("kindness", "being caring and helpful", "kabaitan", "pagkamaayo",
          "They had shown kindness to a man near their home."),
    vocab("community", "people living in the same area", "pamayanan", "komunidad",
          "Jio saw an elderly man in the community."),
    vocab("assisted", "helped someone", "tinulungan", "gitabangan",
          "Mark Russel and Laica assisted him."),
    vocab("carried", "held and moved something", "dinala", "gidala",
          "The man carried two big bags."),
]

S2 = {
    "_source_story": S2_STORY,
    "id": 2,
    "session": 2,
    "title": "The Helpful Neighbors",
    "location": "The neighbourhood",
    "environment": "village",
    "illustration": "village",
    "map_note": "Where kindness lives",
    "map_position": {"x": 0.68, "y": 0.175},
    "is_placeholder": False,
    "content_ready": True,
    "content_status": "ready",
    "required_score": 0.8,
    "description": "Children help an elderly neighbour carry heavy bags.",
    "competency": "Identify word meanings, recognize important details, identify the main idea, and draw conclusions from characters' actions.",
    "competency_chunk": "Identify the meaning of unfamiliar words in a literary text, recognize important details, identify the main idea, and draw a conclusion based on the characters' actions.",
    "learning_objective": "At the end of the session, Grade 4 learners should be able to identify the meanings of selected words, recognize important details in the story, state its main idea, and explain the lesson about helping others.",
    "learn_title": "Learn About Helpful Neighbors",
    "learn_intro": "Help learners understand vocabulary and reading comprehension skills before reading the story.",
    "learn_body": [
        "Each vocabulary card contains a word, a simple English meaning, a Filipino translation, and a Cebuano translation.",
        "Learners tap each vocabulary card, read the meaning, and connect the word to its illustration. The application provides simple examples related to helping neighbors. Learners may revisit the cards whenever they encounter unfamiliar words in the story.",
    ],
    "designated_game": "word_search",
    "pages": [
        page("One day, Jio saw an elderly man in the community.", "village"),
        page('The man carried two big bags. He was slow and tired. "Let us help him," said Jio.', "village"),
        page("Mark Russel and Laica assisted him. They took the bags. Katelyn ran to the gate and got it open. Andrei set the bags on the table.", "village"),
        page('The man smiled. "Thank you, kids!" he said. They all felt glad. They had shown kindness to a man near their home.', "village"),
    ],
    "explore_questions": [
        mc("s2_q1", "detail", "Who noticed the elderly neighbor carrying heavy bags?",
           ["Jio", "Katelyn", "Andrei"], 0,
           "Jio noticed the elderly neighbor carrying heavy bags."),
        mc("s2_q2", "detail", "What was the neighbor carrying?",
           ["Heavy bags", "Books", "Flowers"], 0,
           "The neighbor was carrying heavy bags."),
        mc("s2_q3", "detail", "Who helped carry the bags?",
           ["Mark Russel and Laica", "Katelyn and Andrei", "Jio"], 0,
           "Mark Russel and Laica assisted him and took the bags."),
        mc("s2_q4", "detail", "What did Katelyn do?",
           ["She opened the gate.", "She carried the heavy bags.",
            "She set the bags on the table."], 0,
           "Katelyn ran to the gate and got it open."),
        mc("s2_q5", "main_idea", "What is the main idea of the story?",
           ["The children helped their elderly neighbor.",
            "The children went to the market.",
            "The children played inside the house."], 0,
           "The children helped their elderly neighbor."),
        mc("s2_q6", "inference", "What lesson can we learn from the story?",
           ["We should be kind and help others when we can.",
            "We should keep to ourselves and not talk to anyone.",
            "We should hurry home before the sun goes down."], 0,
           "We should be kind and help others when we can."),
    ],
    "vocabulary": S2_VOCAB,
    "activities": [
        mc("s2_sim_elderly", "vocabulary", "Choose the meaning of elderly.",
           ["A young child", "An older person", "A school building"], 1,
           "Elderly means an older person.", "Look at the Word Help card for elderly."),
        mc("s2_sim_bags", "detail",
           "Complete the sentence: Jio saw his neighbor carrying heavy _____.",
           ["bags", "books", "flowers"], 0,
           "The neighbor was carrying heavy bags.", "What was heavy in the story?"),
        mc("s2_sim_gate", "detail", "Who opened the gate?",
           ["Laica", "Katelyn", "Jio"], 1,
           "Katelyn ran to the gate and got it open.", "Reread the part about the gate."),
        mc("s2_sim_main_idea", "main_idea", "Choose the best main idea.",
           ["The children helped their elderly neighbor.",
            "The children went to the market.",
            "The children played inside the house."], 0,
           "The children helped their elderly neighbor.",
           "What did the children do in the story?"),
        mc("s2_sim_conclusion", "inference", "What can you conclude about the children?",
           ["They are helpful.", "They are careless.",
            "They do not care about others."], 0,
           "They are helpful, because they helped the neighbor carry the bags.",
           "What did the children actually do?"),
    ],
    "game_content": {
        "word_search": {
            "title": "Word Search — Find the Helpful Words!",
            "intro": "Find each target word in the letter grid, then answer the story questions.",
            "grid_size": 10,
            "words": [
                {"word": "KINDNESS", "meaning": "being caring and helpful"},
                {"word": "ELDERLY", "meaning": "an older person"},
                {"word": "COMMUNITY", "meaning": "people living in the same area"},
                {"word": "ASSISTED", "meaning": "helped someone"},
                {"word": "CARRIED", "meaning": "held and moved something"},
            ],
            "questions": [
                {"id": "s2_game_q1", "prompt": "Who noticed the elderly neighbor?",
                 "choices": ["Jio", "Katelyn", "Andrei"], "answer": 0,
                 "skill": "detail",
                 "explanation": "Jio noticed the elderly neighbor carrying heavy bags."},
                {"id": "s2_game_q2", "prompt": "What does kindness mean?",
                 "choices": ["Being careless", "Being caring and helpful",
                              "Leaving a task unfinished"], "answer": 1,
                 "skill": "vocabulary",
                 "explanation": "Kindness means being caring and helpful."},
                {"id": "s2_game_q3", "prompt": "What did Mark Russel and Laica do?",
                 "choices": ["They opened the gate.", "They set the bags on the table.",
                              "They helped carry the bags."], "answer": 2,
                 "skill": "detail",
                 "explanation": "Mark Russel and Laica assisted him and took the bags."},
                {"id": "s2_game_q4", "prompt": "What is the main idea of the story?",
                 "choices": ["The children helped their elderly neighbor.",
                              "The children went to the market.",
                              "The children played inside the house."], "answer": 0,
                 "skill": "main_idea",
                 "explanation": "The children helped their elderly neighbor."},
                {"id": "s2_game_q5", "prompt": "What lesson does the story teach?",
                 "choices": ["We should help others and show kindness.",
                              "Heavy bags are easy to carry alone.",
                              "We should not speak to our neighbors."], "answer": 0,
                 "skill": "inference",
                 "explanation": "The story teaches us to help others and show kindness."},
            ],
        }
    },
}

# --------------------------------------------------------------------------
# Session 3 - A Sunday Visit
# --------------------------------------------------------------------------
S3_STORY = (
    'One Sunday, John Marco, Rigie, and Reonah went to church. Sweet said, '
    '"Talk quietly and show respect to all." The kids sat still. Then they saw '
    'a visitor. She was old, and she had no seat. Meldred politely said, "Come '
    'with me, please." He guided the visitor to a seat. The visitor said, '
    '"Thank you!" The kids felt glad.'
)

S3_VOCAB = [
    vocab("respect", "treating others with care", "paggalang", "pagtahod",
          'Sweet said, "Talk quietly and show respect to all."'),
    vocab("visitor", "someone who comes to a place", "bisita", "bisita",
          "Then they saw a visitor."),
    vocab("politely", "in a respectful way", "nang magalang",
          "sa matinahurong paagi",
          'Meldred politely said, "Come with me, please."'),
    vocab("quietly", "without making much noise", "nang tahimik",
          "sa hilom nga paagi", 'Sweet said, "Talk quietly and show respect to all."'),
    vocab("guided", "showed someone where to go", "ginabayan", "gigiyahan",
          "He guided the visitor to a seat."),
]

S3 = {
    "_source_story": S3_STORY,
    "id": 3,
    "session": 3,
    "title": "A Sunday Visit",
    "location": "The church",
    "environment": "church",
    "illustration": "church",
    "map_note": "Where order is learned",
    "map_position": {"x": 0.33, "y": 0.3},
    "is_placeholder": False,
    "content_ready": True,
    "content_status": "ready",
    "required_score": 0.8,
    "description": "Three children visit the church and help an older visitor.",
    "competency": "Identify key details and arrange events in sequence, including beginning, middle, and ending.",
    "competency_chunk": "Identify key details and arrange the events of a literary text in the correct sequence using the beginning, middle, and ending of the story.",
    "learning_objective": "At the end of the session, Grade 4 learners should be able to identify important story events, arrange illustrated events in chronological order, and explain the lesson about respect and helping others.",
    "learn_title": "Learn About Story Sequence",
    "learn_intro": "Teach learners how to recognize the order of events in a story.",
    "learn_body": [
        "The screen introduces the meaning of story sequence through illustrated examples. It explains that events happen in an order: first, next, then, and finally.",
        "Learners examine sample pictures and identify which event happens first and which follows. The application explains that understanding the order of events helps readers understand what happened in a story.",
    ],
    "designated_game": "picture_order",
    "pages": [
        page("One Sunday, John Marco, Rigie, and Reonah went to church.", "church"),
        page('Sweet said, "Talk quietly and show respect to all." The kids sat still.', "church"),
        page('Then they saw a visitor. She was old, and she had no seat. Meldred politely said, "Come with me, please." He guided the visitor to a seat.', "church"),
        page('The visitor said, "Thank you!" The kids felt glad.', "church"),
    ],
    "explore_questions": [
        mc("s3_q1", "detail", "Where did John Marco, Rigie, and Reonah go?",
           ["They went to the church.", "They went to the market.",
            "They went to the river."], 0,
           "They went to the church."),
        mc("s3_q2", "detail", "Who reminded the children to speak quietly?",
           ["Sweet", "Meldred", "John Marco"], 0,
           'Sweet said, "Talk quietly and show respect to all."'),
        mc("s3_q3", "detail", "What did the children see during their visit?",
           ["An older visitor looking for a seat.", "A basket of vegetables.",
            "A boat on the river."], 0,
           "They saw an older visitor looking for a seat."),
        mc("s3_q4", "detail", "Who helped the older visitor?",
           ["Meldred", "Sweet", "The visitor"], 0,
           "Meldred guided the visitor to a seat."),
        mc("s3_q5", "ordering", "What happened after Meldred helped the visitor?",
           ["The visitor thanked Meldred.", "The children left the church.",
            "Sweet spoke loudly."], 0,
           "The visitor thanked Meldred."),
        mc("s3_q6", "inference", "What lesson can we learn from the story?",
           ["We should respect others and help people who need assistance.",
            "We should always run inside the church.",
            "We should never speak to older people."], 0,
           "We should respect others and help people who need assistance."),
    ],
    "vocabulary": S3_VOCAB,
    "activities": [
        ordering("s3_sim_order", "ordering",
                 "Arrange these events in the correct order.",
                 "What happened first, next, then and finally?",
                 "The children went to church, then Sweet reminded them, then Meldred helped the visitor, and last the visitor thanked Meldred.",
                 ["The children visited the church.",
                  "Sweet reminded the children to speak quietly.",
                  "Meldred helped the older visitor find a seat.",
                  "The visitor thanked Meldred."]),
        mc("s3_sim_first", "ordering", "Which event happened first?",
           ["The children visited the church.",
            "Sweet reminded the children to speak quietly.",
            "Meldred helped the older visitor find a seat."], 0,
           "The children visited the church. That is the beginning of the story.",
           "Think about where the story begins."),
        mc("s3_sim_after_reminder", "ordering",
           "Which event happened after Sweet's reminder?",
           ["The children visited the church.",
            "Meldred helped the older visitor find a seat.",
            "The visitor thanked Meldred."], 1,
           "Meldred helped the older visitor find a seat.",
           "What did they do after Sweet spoke to them?"),
        mc("s3_sim_last", "ordering", "Which event happened last?",
           ["The children visited the church.",
            "Sweet reminded the children to speak quietly.",
            "The visitor thanked Meldred."], 2,
           "The visitor thanked Meldred. That is the ending.",
           "Think about the ending of the story."),
        mc("s3_sim_why", "inference",
           "Why is it important to arrange events correctly?",
           ["It helps us understand what happened in the story.",
            "It makes the story longer.", "It is not important at all."], 0,
           "It helps us understand what happened in the story.",
           "Think about what order helps a reader."),
    ],
    "game_content": {
        "picture_order": {
            "title": "Put the Pictures in Order — A Sunday Visit!",
            "intro": "Place the four pictures in the order they happened, from first to last.",
            "cards": [
                {"id": "pic_a", "label": "A",
                 "text": "John Marco, Rigie, and Reonah arrive at the church.",
                 "illustration": "church"},
                {"id": "pic_b", "label": "B",
                 "text": "Sweet reminds the children to speak quietly.",
                 "illustration": "church"},
                {"id": "pic_c", "label": "C",
                 "text": "Meldred helps an older visitor find a seat.",
                 "illustration": "church"},
                {"id": "pic_d", "label": "D",
                 "text": "The visitor thanks Meldred, and the children continue their visit peacefully.",
                 "illustration": "church"},
            ],
            "questions": [
                {"id": "s3_game_q1", "prompt": "What happened first in the story?",
                 "choices": ["The children visited the church.",
                              "Sweet reminded them to speak quietly.",
                              "Meldred helped the older visitor."], "answer": 0,
                 "skill": "ordering",
                 "explanation": "The children visited the church first."},
                {"id": "s3_game_q2", "prompt": "Who reminded the children to speak quietly?",
                 "choices": ["Sweet", "Meldred", "John Marco"], "answer": 0,
                 "skill": "detail",
                 "explanation": "Sweet reminded the children to speak quietly and show respect."},
                {"id": "s3_game_q3", "prompt": "What did Meldred do?",
                 "choices": ["Meldred helped an older visitor find a seat.",
                              "Meldred opened the church gate.", "Meldred went home."],
                 "answer": 0, "skill": "detail",
                 "explanation": "Meldred helped an older visitor find a seat."},
                {"id": "s3_game_q4", "prompt": "What happened after Meldred helped the visitor?",
                 "choices": ["The visitor thanked Meldred.",
                              "The children left the church.", "Sweet spoke loudly."],
                 "answer": 0, "skill": "ordering",
                 "explanation": "The visitor thanked Meldred."},
                {"id": "s3_game_q5", "prompt": "What lesson does the story teach?",
                 "choices": ["We should respect others and help people who need assistance.",
                              "We should always run inside the church.",
                              "We should never speak to older people."], "answer": 0,
                 "skill": "inference",
                 "explanation": "The story teaches us to respect others and to help people who need assistance."},
            ],
        }
    },
}

# --------------------------------------------------------------------------
# Session 4 - The Helpful Classmates
# --------------------------------------------------------------------------
S4_STORY = (
    'Christian read a story in class. He saw an unfamiliar word. He felt '
    'confused. "I do not get it," he said. He asked LJ Matt for help. LJ Matt '
    'read the line with him. Irish May explained the word. She showed him a clue '
    'in the words next to it. Jed Riane and Eric helped Christian read the '
    'paragraph one more time. Then Christian got it! He knew what the story was '
    'about. "Thank you, Jed Riane, Eric, LJ Matt, and Irish May," he said.'
)

S4_VOCAB = [
    vocab("unfamiliar", "not known or recognized", "Hindi pamilyar",
          "Dili pamilyar", "He saw an unfamiliar word."),
    vocab("explained", "made something easier to understand", "Ipinaliwanag",
          "Gipasabot", "Irish May explained the word."),
    vocab("paragraph", "a group of sentences about one main idea", "Talata",
          "Parapo", "Jed Riane and Eric helped Christian read the paragraph one more time."),
    vocab("clue", "information that helps someone understand or solve something",
          "Palatandaan", "Timailhan",
          "She showed him a clue in the words next to it."),
    vocab("confused", "unsure or unable to understand something", "Nalilito",
          "Naglibog", "He felt confused."),
]

S4 = {
    "_source_story": S4_STORY,
    "id": 4,
    "session": 4,
    "title": "The Helpful Classmates",
    "location": "The classroom",
    "environment": "school",
    "illustration": "school",
    "map_note": "Where clues hide",
    "map_position": {"x": 0.7, "y": 0.425},
    "is_placeholder": False,
    "content_ready": True,
    "content_status": "ready",
    "required_score": 0.8,
    "description": "Christian asks his classmates for help with an unfamiliar word.",
    "competency": "Identify the main idea and supporting details; use context clues and multilingual support to understand unfamiliar words.",
    "competency_chunk": "Identifying the main idea and supporting details in a literary text while using context clues and multilingual vocabulary support to understand unfamiliar words.",
    "learning_objective": "At the end of the session, learners will be able to identify the main idea of the story, use context clues to explain unfamiliar words, identify supporting details, and complete the Word Hunt game.",
    "learn_title": "Learn About Context Clues",
    "learn_intro": "Help learners understand context clues and reading comprehension skills before reading the story.",
    "learn_body": [
        "The application explains that context clues are words or sentences around an unfamiliar word that help readers understand its meaning.",
        'For example, if a character asks for help because a word is difficult, and a classmate explains it, the surrounding sentences help readers understand what "explained" means.',
    ],
    "designated_game": "word_hunt",
    "pages": [
        page("Christian read a story in class.", "school"),
        page('He saw an unfamiliar word. He felt confused. "I do not get it," he said.', "school"),
        page("He asked LJ Matt for help. LJ Matt read the line with him. Irish May explained the word. She showed him a clue in the words next to it.", "school"),
        page('Jed Riane and Eric helped Christian read the paragraph one more time. Then Christian got it! He knew what the story was about. "Thank you, Jed Riane, Eric, LJ Matt, and Irish May," he said.', "school"),
    ],
    "explore_questions": [
        mc("s4_q1", "detail", "What problem did Christian experience?",
           ["He did not understand an unfamiliar word.",
            "He lost his book.", "He could not find his classroom."], 0,
           "He did not understand an unfamiliar word."),
        mc("s4_q2", "detail", "Who read the sentence with Christian?",
           ["LJ Matt", "Eric", "Irish May"], 0,
           "LJ Matt read the line with him."),
        mc("s4_q3", "detail", "How did Irish May help?",
           ["She explained what the word meant and showed him a clue in the words around it.",
            "She read the whole story to the class.",
            "She gave Christian a new book."], 0,
           "She explained what the word meant and showed him a clue in the words around it."),
        mc("s4_q4", "detail",
           "What did Jed Riane and Eric help Christian do?",
           ["They helped him reread the paragraph so he could understand the story.",
            "They helped him carry his bag home.",
            "They helped him write a new story."], 0,
           "They helped him reread the paragraph so he could understand the story."),
        mc("s4_q5", "inference", "What is the main lesson of the story?",
           ["Readers can improve their understanding by using context clues, rereading, and asking for help.",
            "A reader should never ask a classmate for help.",
            "Only the teacher can explain a new word."], 0,
           "Readers can improve their understanding by using context clues, rereading, and asking for help."),
    ],
    "vocabulary": S4_VOCAB,
    "activities": [
        mc("s4_sim_context_clue", "vocabulary",
           "What does explained mean in this context?",
           ["Made something easier to understand.",
            "Read a sentence out loud.", "Wrote a new word on the board."], 0,
           "Explained means made something easier to understand.",
           "Look at the words around explained.",
           'Christian felt confused by an unfamiliar word. Irish May explained what it meant and helped him understand it.'),
        match(
            "s4_sim_main_or_detail", "main_idea",
            "Main Idea or Supporting Detail?",
            "The main idea is what the whole story is mostly about.",
            "The main idea is the big idea of the story. The other statements are details that support it.",
            [
                pair("Christian had trouble understanding a word.",
                     ["Main idea", "Supporting detail"], 1,
                     "This is a supporting detail. It is one event in the story."),
                pair("Classmates helped Christian understand the reading.",
                     ["Main idea", "Supporting detail"], 0,
                     "This is the main idea. The whole story shows classmates helping Christian."),
                pair("LJ Matt read the sentence with Christian.",
                     ["Main idea", "Supporting detail"], 1,
                     "This is a supporting detail. It shows one way a classmate helped."),
            ],
        ),
        match(
            "s4_sim_reread_select", "vocabulary",
            "Reread and select the best meaning of each word.",
            "Read the sentence again and look at the words around the word.",
            "Each word was matched with the meaning that fits the story.",
            [
                pair("unfamiliar", ["not known or recognized",
                                     "easy to read", "written in a book"], 0,
                     "Unfamiliar means not known or recognized."),
                pair("explained", ["made something easier to understand",
                                    "copied the word", "closed the book"], 0,
                     "Explained means made something easier to understand."),
                pair("paragraph", ["a group of sentences about one main idea",
                                    "a single letter", "the cover of a book"], 0,
                     "A paragraph is a group of sentences about one main idea."),
                pair("clue", ["information that helps someone understand or solve something",
                               "a kind of chair", "a loud sound"], 0,
                     "A clue is information that helps someone understand or solve something."),
                pair("confused", ["unsure or unable to understand something",
                                   "very happy", "fast asleep"], 0,
                     "Confused means unsure or unable to understand something."),
            ],
        ),
    ],
    "game_content": {
        "word_hunt": {
            "title": "Word Hunt — Find the Hidden Words!",
            "intro": "Find each target word and choose the meaning that fits the story. Then answer the story questions.",
            "hint": "Read the clue from the story, then choose the meaning that fits it.",
            "words": [
                {"id": "w_unfamiliar", "word": "unfamiliar",
                 "meaning": "not known or recognized",
                 "clue": "He saw an unfamiliar word.",
                 "options": ["not known or recognized", "easy to spell", "read aloud"]},
                {"id": "w_explained", "word": "explained",
                 "meaning": "made something easier to understand",
                 "clue": "Irish May explained the word.",
                 "options": ["made something easier to understand", "copied the word",
                              "closed the book"]},
                {"id": "w_paragraph", "word": "paragraph",
                 "meaning": "a group of sentences about one main idea",
                 "clue": "Jed Riane and Eric helped Christian read the paragraph one more time.",
                 "options": ["a group of sentences about one main idea", "a single letter",
                              "the cover of a book"]},
                {"id": "w_clue", "word": "clue",
                 "meaning": "information that helps someone understand or solve something",
                 "clue": "She showed him a clue in the words next to it.",
                 "options": ["information that helps someone understand or solve something",
                              "a kind of chair", "a loud sound"]},
                {"id": "w_confused", "word": "confused",
                 "meaning": "unsure or unable to understand something",
                 "clue": "He felt confused.",
                 "options": ["unsure or unable to understand something", "very happy",
                              "fast asleep"]},
            ],
            "questions": [
                {"id": "s4_game_q1", "prompt": "What does “unfamiliar” mean?",
                 "choices": ["Not known or recognized.", "Very easy to read.",
                              "Written in a book."], "answer": 0,
                 "skill": "vocabulary",
                 "explanation": "Unfamiliar means not known or recognized."},
                {"id": "s4_game_q2", "prompt": "What is a paragraph?",
                 "choices": ["A group of sentences about one main idea.",
                              "A single word.", "The title of a story."], "answer": 0,
                 "skill": "vocabulary",
                 "explanation": "A paragraph is a group of sentences about one main idea."},
                {"id": "s4_game_q3",
                 "prompt": "Which detail supports the main idea that classmates can help one another understand difficult reading?",
                 "choices": ["Jed Riane and Eric helped Christian read the paragraph again.",
                              "Christian read a story in class.",
                              "The class had a reading lesson."], "answer": 0,
                 "skill": "detail",
                 "explanation": "Jed Riane and Eric helped Christian read the paragraph again."},
                {"id": "s4_game_q4",
                 "prompt": "Read: “Christian felt confused. Then his classmates helped him, and he understood the story.” What does “confused” mean?",
                 "choices": ["Unsure or unable to understand something.",
                              "Happy and excited.", "Ready to go home."], "answer": 0,
                 "skill": "vocabulary",
                 "explanation": "Confused means unsure or unable to understand something."},
                {"id": "s4_game_q5", "prompt": "What is the main idea of the story?",
                 "choices": ["Classmates can help one another understand difficult reading.",
                              "Reading is always easy.", "Classmates should not talk in class."],
                 "answer": 0, "skill": "main_idea",
                 "explanation": "Classmates can help one another understand difficult reading."},
            ],
        }
    },
}

# --------------------------------------------------------------------------
# Session 5 - Our School Garden
# --------------------------------------------------------------------------
S5_STORY = (
    'Jomel and Ricks John got the soil ready. Ayerah put the seedlings in the '
    'garden. Cassandra gave them water. Danilo pulled the weeds. The plants '
    'began to grow. The kids said, "We will maintain the garden. We will come '
    'regularly, once a week." They worked as a team. They saw that plants need '
    'care. They saw that kids can do a lot when they work together.'
)

S5_VOCAB = [
    vocab("seedlings", "young plants", "Mga punla", "Mga punla",
          "Ayerah put the seedlings in the garden."),
    vocab("regularly", "at repeated or planned times", "Nang regular",
          "Kanunay sa gitakdang panahon",
          'The kids said, "We will come regularly, once a week."'),
    vocab("maintain", "take care of something so it stays in good condition",
          "Alagaan", "Atimanon", 'The kids said, "We will maintain the garden."'),
    vocab("soil", "the top layer of earth where plants can grow", "Lupa", "Yuta",
          "Jomel and Ricks John got the soil ready."),
    vocab("weeds", "plants growing where they are not wanted", "Mga damo",
          "Mga sagbot", "Danilo pulled the weeds."),
]

S5 = {
    "_source_story": S5_STORY,
    "id": 5,
    "session": 5,
    "title": "Our School Garden",
    "location": "The school garden",
    "environment": "garden",
    "illustration": "garden",
    "map_note": "Where words grow",
    "map_position": {"x": 0.32, "y": 0.55},
    "is_placeholder": False,
    "content_ready": True,
    "content_status": "ready",
    "required_score": 0.8,
    "description": "Five pupils care for their school garden together.",
    "competency": "Identify the main idea and key details; sequence actions; understand vocabulary about a school experience.",
    "competency_chunk": "Identifying the main idea and key details, sequencing actions, and understanding vocabulary related to a familiar school experience.",
    "learning_objective": "At the end of the session, learners will be able to identify the important steps in caring for a school garden, explain at least five target words, and answer comprehension questions based on the story.",
    "learn_title": "Learn About Our School Garden",
    "learn_intro": "Help learners understand key details, sequencing, and garden-related vocabulary.",
    "learn_body": [
        "The lesson explains that readers can understand a story by noticing the characters' actions and how those actions connect to the main idea.",
    ],
    "designated_game": "word_garden",
    "pages": [
        page("Jomel and Ricks John got the soil ready.", "garden"),
        page("Ayerah put the seedlings in the garden. Cassandra gave them water. Danilo pulled the weeds.", "garden"),
        page('The plants began to grow. The kids said, "We will maintain the garden. We will come regularly, once a week."', "garden"),
        page("They worked as a team. They saw that plants need care. They saw that kids can do a lot when they work together.", "garden"),
    ],
    "explore_questions": [
        mc("s5_q1", "detail", "What did Jomel and Ricks John prepare?",
           ["They prepared the soil.", "They planted the seedlings.",
            "They pulled the weeds."], 0,
           "Jomel and Ricks John got the soil ready."),
        mc("s5_q2", "detail", "Who planted the seedlings?",
           ["Ayerah", "Cassandra", "Danilo"], 0,
           "Ayerah put the seedlings in the garden."),
        mc("s5_q3", "detail", "Who watered the plants?",
           ["Cassandra", "Ayerah", "Jomel"], 0,
           "Cassandra gave them water."),
        mc("s5_q4", "inference", "Why did Danilo remove the weeds?",
           ["To help the garden plants grow more easily.",
            "To make the garden look empty.", "To take the seedlings home."], 0,
           "To help the garden plants grow more easily."),
        mc("s5_q5", "main_idea", "What is the main idea?",
           ["The pupils worked together to care for their school garden.",
            "The pupils played in the garden.", "The pupils bought new plants."], 0,
           "The pupils worked together to care for their school garden."),
    ],
    "vocabulary": S5_VOCAB,
    "activities": [
        ordering("s5_sim_steps", "ordering", "Put the garden steps in order.",
                 "Think about what must happen before a plant can grow.",
                 "Prepare the soil, plant the seedlings, water the plants, and remove the weeds and continue caring for the garden.",
                 ["Prepare the soil.", "Plant the seedlings.", "Water the plants.",
                  "Remove the weeds and continue caring for the garden."]),
        match("s5_sim_match_word", "vocabulary", "Match the word.",
              "Open Word Help if you need to review a word.",
              "Each garden word was matched with its meaning.",
              [
                  pair("Seedlings", ["young plants", "unwanted plants",
                                      "the top layer of earth"], 0,
                       "Seedlings are young plants."),
                  pair("Soil", ["young plants", "earth where plants grow",
                                 "unwanted plants"], 1,
                       "Soil is the earth where plants grow."),
                  pair("Weeds", ["unwanted plants in the garden", "young plants",
                                  "a garden tool"], 0,
                       "Weeds are unwanted plants in the garden."),
                  pair("Maintain", ["take care of something", "pull out plants",
                                     "water once"], 0,
                       "Maintain means take care of something."),
              ]),
        mc("s5_sim_supporting_detail", "detail",
           "Which detail supports the idea that the pupils worked together?",
           ["Different pupils prepared the soil, planted seedlings, watered plants, and removed weeds.",
            "The garden was near the school.", "The plants were green."], 0,
           "Different pupils prepared the soil, planted seedlings, watered plants, and removed weeds.",
           "Look for the sentence that names what each pupil did."),
    ],
    "game_content": {
        "word_garden": {
            "title": "Grow the Word Garden — Help the Plants Grow!",
            "intro": "Answer each question to help the garden grow.",
            "items": [
                {"id": "g1", "word": "seedlings", "plant": "seedling",
                 "prompt": "What are seedlings?",
                 "choices": ["Young plants", "Garden tools", "Old trees"], "answer": 0,
                 "skill": "vocabulary",
                 "explanation": "Seedlings are young plants."},
                {"id": "g2", "word": "soil", "plant": "soil",
                 "prompt": "Who prepared the soil?",
                 "choices": ["Jomel and Ricks John", "Ayerah and Cassandra",
                              "Danilo and Ayerah"], "answer": 0,
                 "skill": "detail",
                 "explanation": "Jomel and Ricks John got the soil ready."},
                {"id": "g3", "word": "maintain", "plant": "leaf",
                 "prompt": "What does “maintain” mean?",
                 "choices": ["Take care of something", "Forget about something",
                              "Pull out every plant"], "answer": 0,
                 "skill": "vocabulary",
                 "explanation": "Maintain means take care of something so it stays in good condition."},
                {"id": "g4", "word": "after", "plant": "flower",
                 "prompt": "Which action happened after the soil was prepared?",
                 "choices": ["The seedlings were planted.", "The weeds were pulled first.",
                              "The garden was closed."], "answer": 0,
                 "skill": "ordering",
                 "explanation": "After the soil was ready, Ayerah planted the seedlings."},
                {"id": "g5", "word": "team", "plant": "plant",
                 "prompt": "What can we conclude about the pupils?",
                 "choices": ["They cooperated and shared responsibility for the garden.",
                              "They each worked alone.", "They did not care for the garden."], "answer": 0,
                 "skill": "inference",
                 "explanation": "They cooperated and shared responsibility for the garden."},
            ],
        }
    },
}

# --------------------------------------------------------------------------
# Session 6 - The Safe Road
# --------------------------------------------------------------------------
S6_STORY = (
    'Kyrie, Jed, and Jazzriel walked to school. Part of the road was slippery. '
    'Marian Jean said, "Look at the road conditions." Jean Me suggested a safer '
    'way to go. Nick said, "Watch for cars." The kids took the safe path. They '
    'walked cautiously. They knew to look at the road and make safe picks. That '
    'keeps each pedestrian safe.'
)

S6_VOCAB = [
    vocab("slippery", "easy to slide on", "Madulas", "Danlog",
          "Part of the road was slippery."),
    vocab("suggested", "offered an idea or recommendation", "Iminungkahi",
          "Gisugyot", "Jean Me suggested a safer way to go."),
    vocab("conditions", "the way things are at a particular time",
          "Mga kalagayan", "Mga kahimtang",
          'Marian Jean said, "Look at the road conditions."'),
    vocab("pedestrian", "a person walking along a road or path",
          "Taong naglalakad", "Tawo nga naglakaw",
          "That keeps each pedestrian safe."),
    vocab("cautiously", "carefully to avoid danger or mistakes",
          "Nang maingat", "Sa mabinantayong paagi", "They walked cautiously."),
]

S6 = {
    "_source_story": S6_STORY,
    "id": 6,
    "session": 6,
    "title": "The Safe Road",
    "location": "The road to school",
    "environment": "road",
    "illustration": "road",
    "map_note": "Where safety is learned",
    "map_position": {"x": 0.68, "y": 0.675},
    "is_placeholder": False,
    "content_ready": True,
    "content_status": "ready",
    "required_score": 0.8,
    "description": "Friends choose a safe path to school.",
    "competency": "Understand vocabulary in context; identify key details and event order; interpret actions and decisions, including problem and solution.",
    "competency_chunk": "Understanding vocabulary in context, identifying key details and event order, and interpreting actions and decisions described in a literary text.",
    "learning_objective": "At the end of the session, learners will be able to identify the safety problem and responses in the story, explain at least five target words, and arrange words into meaningful sentences that reflect the events.",
    "learn_title": "Learn About Road Safety",
    "learn_intro": "Help learners understand problem-solution structure and safety-related vocabulary.",
    "learn_body": [
        "A short lesson explains that readers can understand a story by identifying a problem, the actions characters take, and the results of those actions.",
    ],
    "designated_game": "sentence_builder",
    "pages": [
        page("Kyrie, Jed, and Jazzriel walked to school. Part of the road was slippery.", "road"),
        page('Marian Jean said, "Look at the road conditions." Jean Me suggested a safer way to go. Nick said, "Watch for cars."', "road"),
        page("The kids took the safe path. They walked cautiously. They knew to look at the road and make safe picks.", "road"),
        page("That keeps each pedestrian safe.", "road"),
    ],
    "explore_questions": [
        mc("s6_q1", "detail", "What problem did the children notice?",
           ["Part of the road was slippery.", "The school was closed.",
            "Their books were missing."], 0,
           "Part of the road was slippery."),
        mc("s6_q2", "detail", "Who suggested using a safer walkway?",
           ["Jean Me", "Marian Jean", "Nick"], 0,
           "Jean Me suggested a safer way to go."),
        mc("s6_q3", "detail", "What did Nick remind the children to do?",
           ["Watch for passing vehicles.", "Run across the road.",
            "Take the shortest path."], 0,
           'Nick said, "Watch for cars."'),
        mc("s6_q4", "vocabulary", "What does “cautiously” mean?",
           ["Carefully to avoid danger or mistakes.", "Very quickly.",
            "Without looking."], 0,
           "Cautiously means carefully to avoid danger or mistakes."),
        mc("s6_q5", "inference", "What can we conclude from the story?",
           ["Careful decisions and awareness of road conditions can help pedestrians stay safe.",
            "The road is never dangerous.", "Children should walk alone."], 0,
           "Careful decisions and awareness of road conditions can help pedestrians stay safe."),
    ],
    "vocabulary": S6_VOCAB,
    "activities": [
        sentence_order("s6_sim_arrange_1", "sentence_meaning",
                       "Arrange the words to make a sentence.",
                       "Which word tells what the road was like?",
                       "The road was slippery.",
                       ["The", "road", "was", "slippery"]),
        sentence_order("s6_sim_arrange_2", "sentence_meaning",
                       "Arrange the words to make a sentence.",
                       "Start with the person who suggested the safer way.",
                       "Jean Me suggested using a safer walkway.",
                       ["Jean", "Me", "suggested", "using", "a", "safer", "walkway"]),
        complete("s6_sim_complete", "vocabulary",
                 "Complete the sentence.",
                 "The road was ______, so the children walked cautiously.",
                 ["slippery", "safe", "careful"], 0,
                 "Which word tells why the children had to be careful?",
                 "The road was slippery, so the children walked cautiously."),
        match("s6_sim_action_purpose", "inference",
              "Match the action with its purpose.",
              "Think about why each action keeps a pedestrian safe.",
              "Each action was matched with the purpose it serves.",
              [
                  pair("Watch for vehicles", ["notice possible road danger",
                                               "choose a safer route",
                                               "move carefully"], 0,
                       "Watching for vehicles helps notice possible road danger."),
                  pair("Use a safer walkway", ["notice possible road danger",
                                                "choose a safer route",
                                                "move carefully"], 1,
                       "Using a safer walkway means choosing a safer route."),
                  pair("Walk cautiously", ["notice possible road danger",
                                            "choose a safer route",
                                            "move carefully"], 2,
                       "Walking cautiously means moving carefully."),
              ]),
        ordering("s6_sim_events", "ordering", "Put the events in order.",
                 "Start with the problem the children saw.",
                 "The children saw that part of the road was slippery, Jean Me suggested a safer walkway, the children took the safer walkway, and then they walked cautiously.",
                 ["The children saw that part of the road was slippery.",
                  "Jean Me suggested using a safer walkway.",
                  "The children took the safer walkway.",
                  "The children walked cautiously."]),
    ],
    "game_content": {
        "sentence_builder": {
            "title": "Tap to Make a Sentence — Build Safe Sentences!",
            "intro": "Build each sentence from the story, then answer the story questions.",
            "sentences": [
                {"id": "s6_sentence_1", "words": ["The", "road", "was", "slippery"],
                 "extra_words": ["safe"], "answer": ["The", "road", "was", "slippery"],
                 "meaning": "The road was slippery.",
                 "skill": "sentence_meaning",
                 "explanation": "The road was slippery. That was the problem in the story."},
                {"id": "s6_sentence_2",
                 "words": ["Jean", "Me", "suggested", "using", "a", "safer", "walkway"],
                 "extra_words": ["carefully"],
                 "answer": ["Jean", "Me", "suggested", "using", "a", "safer", "walkway"],
                 "meaning": "Jean Me suggested using a safer walkway.",
                 "skill": "sentence_meaning",
                 "explanation": "Jean Me suggested using a safer walkway."},
            ],
            "questions": [
                {"id": "s6_game_q3", "prompt": "Which event happened first? Tap the correct sentence.",
                 "choices": ["The children walked cautiously.",
                              "The children saw that part of the road was slippery.",
                              "The children took the safer walkway."], "answer": 1,
                 "skill": "ordering",
                 "explanation": "The children saw that part of the road was slippery first."},
                {"id": "s6_game_q4", "prompt": "What does “pedestrian” mean?",
                 "choices": ["A person walking along a road or path.",
                              "A driver of a car.", "A kind of road sign."], "answer": 0,
                 "skill": "vocabulary",
                 "explanation": "A pedestrian is a person walking along a road or path."},
                {"id": "s6_game_q5", "prompt": "Which statement expresses the main lesson?",
                 "choices": ["People should notice road conditions and make careful decisions to stay safe",
                              "People should always run across the road.",
                              "People should ignore the road."], "answer": 0,
                 "skill": "inference",
                 "explanation": "People should notice road conditions and make careful decisions to stay safe."},
            ],
        }
    },
}

# --------------------------------------------------------------------------
# Session 7 - Helping Our Barangay
# --------------------------------------------------------------------------
S7_STORY = (
    'Roy Jr., Andrey, and Clarence went to the barangay hall. They participated '
    'in a clean-up. Hanna Larissa and Elizabeth organized the tools. Joyful '
    'collected the sacks for trash. The tools and sacks were the supplies. The '
    'kids worked as a team. Soon all was set. They learned that it is good to '
    'work together. It made the place better. Each kid had a responsibility. '
    'Each one did a good job.'
)

S7_VOCAB = [
    vocab("collected", "gathered things together", "Tinipon", "Gipundok",
          "Joyful collected the sacks for trash."),
    vocab("responsibility", "a duty that someone should do", "Pananagutan",
          "Responsibilidad", "Each kid had a responsibility."),
    vocab("organized", "arranged things in order", "Inayos", "Gihan-ay",
          "Hanna Larissa and Elizabeth organized the tools."),
    vocab("supplies", "materials or items needed for a task", "Mga kagamitan",
          "Mga gamit", "The tools and sacks were the supplies."),
    vocab("participated", "took part in an activity", "Nakilahok", "Miapil",
          "They participated in a clean-up."),
]

S7 = {
    "_source_story": S7_STORY,
    "id": 7,
    "session": 7,
    "title": "Helping Our Barangay",
    "location": "The barangay hall",
    "environment": "barangay",
    "illustration": "barangay",
    "map_note": "Where neighbours help",
    "map_position": {"x": 0.33, "y": 0.8},
    "is_placeholder": False,
    "content_ready": True,
    "content_status": "ready",
    "required_score": 0.8,
    "description": "Children prepare for a barangay clean-up together.",
    "competency": "Identify the main idea and key details; understand vocabulary; draw conclusions about community cooperation.",
    "competency_chunk": "Identifying the main idea, recognizing key details, understanding vocabulary, and drawing conclusions about community cooperation.",
    "learning_objective": "At the end of the session, learners will be able to identify the important actions in the story, explain at least five vocabulary words, and complete the Barangay Mission Board using information from the text.",
    "learn_title": "Learn About Helping Our Barangay",
    "learn_intro": "Help learners understand main ideas, supporting details, and community-related vocabulary.",
    "learn_body": [
        "A short explanation introduces main ideas, supporting details, and the importance of reading carefully to understand what characters do.",
    ],
    "designated_game": "mission_board",
    "pages": [
        page("Roy Jr., Andrey, and Clarence went to the barangay hall. They participated in a clean-up.", "barangay"),
        page("Hanna Larissa and Elizabeth organized the tools. Joyful collected the sacks for trash.", "barangay"),
        page("The tools and sacks were the supplies. The kids worked as a team. Soon all was set.", "barangay"),
        page("They learned that it is good to work together. It made the place better. Each kid had a responsibility. Each one did a good job.", "barangay"),
    ],
    "explore_questions": [
        mc("s7_q1", "detail", "Why did the children visit the barangay hall?",
           ["They visited to help prepare for a community clean-up.",
            "They visited to buy snacks.", "They visited to play basketball."], 0,
           "They visited to help prepare for a community clean-up."),
        mc("s7_q2", "detail", "Who organized the cleaning tools?",
           ["Hanna Larissa and Elizabeth", "Joyful and Clarence",
            "Roy Jr. and Andrey"], 0,
           "Hanna Larissa and Elizabeth organized the tools."),
        mc("s7_q3", "detail", "What did Joyful collect?",
           ["Sacks for the trash.", "The cleaning tools.", "The children's bags."], 0,
           "Joyful collected the sacks for trash."),
        mc("s7_q4", "vocabulary", "What does “participated” mean?",
           ["Took part in an activity.", "Watched from far away.",
            "Finished an activity alone."], 0,
           "Participated means took part in an activity."),
        mc("s7_q5", "main_idea", "What is the main idea of the story?",
           ["Children can help their community by cooperating and completing their responsibilities.",
            "The barangay hall is a big building.", "Cleaning tools are hard to find."], 0,
           "Children can help their community by cooperating and completing their responsibilities."),
    ],
    "vocabulary": S7_VOCAB,
    "activities": [
        match("s7_sim_person_action", "detail", "Match the person and action.",
              "Reread the story to see who did each job.",
              "Each person was matched with the action they did in the story.",
              [
                  pair("Hanna Larissa and Elizabeth",
                       ["organized the tools", "collected sacks",
                        "participated in getting ready for the clean-up"], 0,
                       "Hanna Larissa and Elizabeth organized the tools."),
                  pair("Joyful", ["organized the tools", "collected sacks",
                                   "participated in getting ready for the clean-up"], 1,
                       "Joyful collected the sacks for trash."),
                  pair("Roy Jr., Andrey, and Clarence",
                       ["organized the tools", "collected sacks",
                        "participated in getting ready for the clean-up"], 2,
                       "Roy Jr., Andrey, and Clarence participated in getting ready for the clean-up."),
              ]),
        mc("s7_sim_supporting_detail", "detail",
           "Which detail supports the idea that the children worked together?",
           ["They organized tools and collected sacks for the clean-up.",
            "The barangay hall was near the road.", "The children went home early."], 0,
           "They organized tools and collected sacks for the clean-up.",
           "Look for the actions that different children did."),
        mc("s7_sim_vocabulary", "vocabulary",
           "Complete the sentence.",
           ["participated", "collected", "organized"], 0,
           "Participated means took part in an activity.",
           "Which word means took part?",
           'The children ______ in preparing for the clean-up.'),
    ],
    "game_content": {
        "mission_board": {
            "title": "Barangay Mission Board — Complete the Missions!",
            "intro": "Complete five missions by answering questions about the story.",
            "missions": [],
            "questions": [
                {"id": "s7_game_q1", "mission": "Mission 1: The clean-up",
                 "prompt": "What was the community preparing for?",
                 "choices": ["A community clean-up.", "A school program.",
                              "A birthday party."], "answer": 0,
                 "skill": "detail",
                 "explanation": "The children participated in a clean-up at the barangay hall."},
                {"id": "s7_game_q2", "mission": "Mission 2: The tools",
                 "prompt": "What does “organized” mean?",
                 "choices": ["Arranged things in order.", "Threw things away.",
                              "Bought new things."], "answer": 0,
                 "skill": "vocabulary",
                 "explanation": "Organized means arranged things in order."},
                {"id": "s7_game_q3", "mission": "Mission 3: The sacks",
                 "prompt": "What did Joyful collect?",
                 "choices": ["Sacks for the trash.", "The cleaning tools.",
                              "The children's bags."], "answer": 0,
                 "skill": "detail",
                 "explanation": "Joyful collected the sacks for trash."},
                {"id": "s7_game_q4", "mission": "Mission 4: The duty",
                 "prompt": "What does “responsibility” mean?",
                 "choices": ["A duty that someone should do.", "A kind of tool.",
                              "A place in the barangay."], "answer": 0,
                 "skill": "vocabulary",
                 "explanation": "Responsibility means a duty that someone should do."},
                {"id": "s7_game_q5", "mission": "Mission 5: The team",
                 "prompt": "What can you conclude about the children?",
                 "choices": ["They cooperated and contributed to a community activity.",
                              "They worked alone and did not help.",
                              "They forgot about the clean-up."], "answer": 0,
                 "skill": "inference",
                 "explanation": "They cooperated and contributed to a community activity."},
            ],
        }
    },
}

# --------------------------------------------------------------------------
# Session 8 - Learning About Our Place
# --------------------------------------------------------------------------
S8_STORY = (
    'Ivan, Thristan, and Frank saw old photographs in town. Elvin and Jhelibeth '
    'helped them take notes. The pictures showed their home. Many folks shared '
    'their memories. The kids heard old tales. That is a tradition. They said, '
    '"We can contribute. We can keep the town clean. We can help our friends." '
    'The kids felt glad. They want to discover more.'
)

S8_VOCAB = [
    vocab("photographs", "pictures taken with a camera", "Mga litrato",
          "Mga litrato", "Ivan, Thristan, and Frank saw old photographs in town."),
    vocab("contribute", "give or do something to help", "Mag-ambag", "Motampo",
          'They said, "We can contribute."'),
    vocab("discover", "find out something new", "Matuklasan", "Madiskobre",
          "They want to discover more."),
    vocab("memories", "things remembered from the past", "Mga alaala",
          "Mga handumanan", "Many folks shared their memories."),
    vocab("tradition", "a custom or practice passed from one generation to another",
          "Tradisyon", "Tradisyon", "That is a tradition."),
]

S8 = {
    "_source_story": S8_STORY,
    "id": 8,
    "session": 8,
    "title": "Learning About Our Place",
    "location": "Our place",
    "environment": "landmark",
    "illustration": "landmark",
    "map_note": "Where we belong",
    "map_position": {"x": 0.67, "y": 0.92},
    "is_placeholder": False,
    "content_ready": True,
    "content_status": "ready",
    "required_score": 0.8,
    "description": "Children learn about their community from old photographs.",
    "competency": "Identify the main idea and key details; draw conclusions; use vocabulary support to understand a story about a local community.",
    "competency_chunk": "Identifying the main idea and key details, drawing conclusions from a literary text, and using vocabulary support to understand a story about a local community.",
    "learning_objective": "At the end of the session, learners will be able to identify the main idea, recognize important details, explain at least five vocabulary words, and answer comprehension questions about the story.",
    "learn_title": "Learn About Our Place",
    "learn_intro": "Help learners identify main ideas and key details in a story about their local community.",
    "learn_body": [
        "The lesson explains that readers can identify a main idea by asking what the story is mostly about and identify key details by noticing important people, objects, actions, and events.",
    ],
    "designated_game": "treasure_quest",
    "pages": [
        page("Ivan, Thristan, and Frank saw old photographs in town.", "landmark"),
        page("Elvin and Jhelibeth helped them take notes. The pictures showed their home.", "landmark"),
        page("Many folks shared their memories. The kids heard old tales. That is a tradition.", "landmark"),
        page('They said, "We can contribute. We can keep the town clean. We can help our friends." The kids felt glad. They want to discover more.', "landmark"),
    ],
    "explore_questions": [
        mc("s8_q1", "detail", "What did the children visit?",
           ["They visited a community display with old photographs.",
            "They visited a new shopping mall.", "They visited a science museum."], 0,
           "They visited a community display with old photographs."),
        mc("s8_q2", "detail", "Who helped write down details?",
           ["Elvin and Jhelibeth", "Ivan and Thristan", "Frank and Elvin"], 0,
           "Elvin and Jhelibeth helped them take notes."),
        mc("s8_q3", "inference", "What can photographs help people do?",
           ["They can help people remember events and learn about their community.",
            "They can help people cook dinner.", "They can help people build a road."], 0,
           "They can help people remember events and learn about their community."),
        mc("s8_q4", "vocabulary", "What does “contribute” mean?",
           ["Give or do something to help.", "Take something away.",
            "Forget about something."], 0,
           "Contribute means give or do something to help."),
        mc("s8_q5", "main_idea", "What is the main idea of the story?",
           ["Learning about a community can help children understand and appreciate their home.",
            "Old photographs are always broken.", "Children should stay indoors."], 0,
           "Learning about a community can help children understand and appreciate their home."),
    ],
    "vocabulary": S8_VOCAB,
    "activities": [
        mc("s8_sim_main_idea", "main_idea", "Choose the main idea.",
           ["The children wanted to buy photographs.",
            "The children learned about their community through photographs and stories.",
            "The children forgot where they lived."], 1,
           "The children learned about their community through photographs and stories.",
           "Ask what the whole story is mostly about."),
        mc("s8_sim_detail", "detail",
           "Who helped write details about the photographs?",
           ["Elvin and Jhelibeth", "Ivan and Frank", "Thristan and Frank"], 0,
           "Elvin and Jhelibeth helped them take notes.",
           "Reread the part about taking notes."),
        complete("s8_sim_vocabulary", "vocabulary",
                 "Complete the vocabulary sentence.",
                 "People can ______ to their community by helping others.",
                 ["contribute", "discover", "forget"], 0,
                 "Which word means give or do something to help?",
                 "Contribute means give or do something to help."),
        mc("s8_sim_conclusion", "inference",
           "What can we conclude about the children’s experience?",
           ["They became more interested in learning about their community.",
            "They became bored and went home.", "They forgot everything they saw."], 0,
           "They became more interested in learning about their community.",
           "Think about what the children said they wanted to do."),
    ],
    "game_content": {
        "treasure_quest": {
            "title": "The Story Treasure Quest — Find the Clues!",
            "intro": "Answer each question to open the next treasure chest.",
            "stops": [
                {"id": "t1", "place": "the town", "prompt": "What are photographs?",
                 "choices": ["Pictures taken with a camera.", "Old letters.",
                              "Wooden frames."], "answer": 0,
                 "skill": "vocabulary",
                 "explanation": "Photographs are pictures taken with a camera."},
                {"id": "t2", "place": "the notes",
                 "prompt": "Who helped write down details about the pictures?",
                 "choices": ["Elvin and Jhelibeth", "Ivan and Thristan",
                              "Frank and Elvin"], "answer": 0,
                 "skill": "detail",
                 "explanation": "Elvin and Jhelibeth helped them take notes."},
                {"id": "t3", "place": "the memories",
                 "prompt": "What does “memories” mean?",
                 "choices": ["Things remembered from the past.", "New photographs.",
                              "Places in town."], "answer": 0,
                 "skill": "vocabulary",
                 "explanation": "Memories are things remembered from the past."},
                {"id": "t4", "place": "the story",
                 "prompt": "What is the main idea of the story?",
                 "choices": ["The children learned about their community through photographs and discussion.",
                              "The children bought old photographs.",
                              "The children cleaned the whole town."], "answer": 0,
                 "skill": "main_idea",
                 "explanation": "The children learned about their community through photographs and discussion."},
                {"id": "t5", "place": "the community",
                 "prompt": "How can children contribute to their community?",
                 "choices": ["They can help others, care for local places, and share useful stories or information.",
                              "They can stay away from their neighbors.",
                              "They can forget about their town."], "answer": 0,
                 "skill": "inference",
                 "explanation": "They can help others, care for local places, and share useful stories or information."},
            ],
        }
    },
}


def main():
    for n, data in enumerate([S1, S2, S3, S4, S5, S6, S7, S8], start=1):
        write_session(n, data)
    print("All eight sessions now carry the client's full content.")


if __name__ == "__main__":
    main()
