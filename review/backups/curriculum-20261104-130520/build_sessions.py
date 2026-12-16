"""Writes the eight session content files from the client's source documents.

Every question, answer, explanation, story passage, vocabulary meaning and
translation in these files is transcribed from:

  * Session-Flow-1-8.docx   - the session flow (competency, LEARN, EXPLORE,
                               SIMULATE, PLAY, question counts)
  * Session 1.docx          - session 1 in full
  * Session 2.docx          - session 2 in full
  * Session 3.docx          - session 3 in full

Sessions 4 to 8 are registered with the flow document's own metadata and are
marked `awaiting_source`, because the story text and answer key for them have
not been supplied. Nothing is invented for them.

Run:  python tools\\build_sessions.py
"""
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(ROOT, "assets", "sessions")
os.makedirs(OUT, exist_ok=True)


def write(name, data):
    path = os.path.join(OUT, name)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")
    print(f"wrote {name}")


# ---------------------------------------------------------------- session 1
SESSION_1 = {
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
    "description": "A family cleans its home together, and every task matters.",
    "competency": "Identify the main idea and key details; understand words "
                  "through context and multilingual support; explain how "
                  "events support the main idea.",
    "competency_chunk": "Identifying the main idea and key details in a short "
                        "literary text, understanding unfamiliar words through "
                        "context and multilingual vocabulary support, and "
                        "explaining how story events support the main idea.",
    "learning_objective": "At the end of the session, learners will be able to "
                           "identify the main idea of the story, recognize at "
                           "least three supporting details, explain at least "
                           "five target vocabulary words using the Word Help "
                           "feature, and complete the main game in Individual "
                           "or Partner Mode.",
    "learn_title": "The Main Idea and Key Details",
    "learn_intro": "The main idea is what a story is mostly about. Key details "
                   "are important pieces of information that help explain the "
                   "main idea.",
    "learn_body": [
        "For example, if a story describes family members cleaning, arranging "
        "things, and watering plants together, the main idea may be that "
        "family members help one another.",
    ],
    "designated_game": "main_idea_board",
    "pages": [
        {
            "illustration": "house",
            "text": "Eric and Jessie Jr. helped their mother clean their "
                    "home. Maria Gleen arranged the plates on the table.",
        },
        {
            "illustration": "house",
            "text": "Trexie swept the floor, while Jheffe Love watered the "
                    "plants outside.",
        },
        {
            "illustration": "house",
            "text": "Everyone completed a different task.",
        },
        {
            "illustration": "house",
            "text": "After cleaning, they looked at their tidy home and felt "
                    "happy because they had worked together.",
        },
    ],
    "explore_questions": [
        {
            "id": "s1_q1",
            "type": "multiple_choice",
            "skill": "main_idea",
            "prompt": "What is the story mainly about?",
            "choices": [
                "The family bought a new house.",
                "Family members helping one another with household tasks.",
                "The family went to school."
            ],
            "answer": 1,
            "explanation": "The story is about family members helping one another with household tasks."
        },
        {
            "id": "s1_q2",
            "type": "multiple_choice",
            "skill": "detail",
            "prompt": "Who arranged the plates?",
            "choices": ["Eric", "Maria Gleen", "Jheffe Love"],
            "answer": 1,
            "explanation": "Maria Gleen arranged the plates on the table."
        },
        {
            "id": "s1_q3",
            "type": "multiple_choice",
            "skill": "detail",
            "prompt": "What did Trexie do?",
            "choices": [
                "Trexie swept the floor.",
                "Maria Gleen arranged the plates.",
                "Jheffe Love watered the plants outside."
            ],
            "answer": 0,
            "explanation": "Trexie swept the floor."
        },
        {
            "id": "s1_q4",
            "type": "multiple_choice",
            "skill": "detail",
            "prompt": "Who watered the plants?",
            "choices": ["Eric", "Jheffe Love", "Trexie"],
            "answer": 1,
            "explanation": "Jheffe Love watered the plants outside."
        },
        {
            "id": "s1_q5",
            "type": "multiple_choice",
            "skill": "inference",
            "prompt": "Why were the family members happy after cleaning?",
            "choices": [
                "They were happy because they worked together and made their home tidy.",
                "Only one person should do all the tasks.",
                "Household tasks are never important."
            ],
            "answer": 0,
            "explanation": "They were happy because they worked together and made their home tidy."
        }
    ],
    "vocabulary": [
        {
            "word": "arranged",
            "meaning": "put things in order",
            "filipino": "Inayos",
            "cebuano": "Gihan-ay",
            "example": "Maria Gleen arranged the plates on the table.",
        },
        {
            "word": "watered",
            "meaning": "gave water to plants",
            "filipino": "Diniligan",
            "cebuano": "Gibubuan og tubig",
            "example": "Jheffe Love watered the plants outside.",
        },
        {
            "word": "cooperation",
            "meaning": "working together to reach a goal",
            "filipino": "Pagtutulungan",
            "cebuano": "Pagtinabangay",
            "example": "Everyone completed a different task, and they had "
                       "worked together.",
        },
        {
            "word": "household",
            "meaning": "relating to a home and its daily tasks",
            "filipino": "Pambahay",
            "cebuano": "May kalabotan sa panimalay",
            "example": "Eric and Jessie Jr. helped their mother clean their "
                       "home.",
        },
        {
            "word": "responsibility",
            "meaning": "a task or duty that someone should do",
            "filipino": "Pananagutan",
            "cebuano": "Responsibilidad",
            "example": "Everyone completed a different task.",
        },
    ],
    "word_help": {
        "a": "a word we use before one thing",
        "eric": "the name of a boy in the story",
        "and": "a word that joins two things together",
        "jessie": "the name of a girl in the story",
        "jr": "short for junior, used after a name",
        "helped": "gave help",
        "their": "belonging to them",
        "mother": "the woman who is a child's parent",
        "clean": "to make something free of dirt",
        "home": "the place where a family lives",
        "maria": "the name of a girl in the story",
        "gleen": "the second name of Maria",
        "arranged": "put things in order",
        "the": "a word we use before a thing we know",
        "plates": "flat round dishes for food",
        "on": "touching the surface of something",
        "table": "a flat piece of furniture with legs",
        "trexie": "the name of a child in the story",
        "swept": "cleaned by brushing",
        "floor": "the flat ground you walk on inside a room",
        "while": "at the same time as",
        "jheffe": "the name of a boy in the story",
        "love": "the name of a boy in the story",
        "watered": "gave water to plants",
        "plants": "living things that grow in the ground",
        "outside": "not inside",
        "everyone": "all the people together",
        "completed": "finished",
        "different": "not the same",
        "task": "a piece of work to do",
        "after": "at a later time than",
        "cleaning": "making something free of dirt",
        "they": "those people",
        "looked": "used the eyes to see",
        "at": "towards",
        "their": "belonging to them",
        "tidy": "neat and in order",
        "felt": "knew in the body or the heart",
        "happy": "feeling glad",
        "because": "the reason why",
        "had": "did or kept something in the past",
        "worked": "did a job",
        "together": "with each other",
    },
    "activities": [
        {
            "id": "s1_sim_main_idea_or_detail",
            "type": "match",
            "skill": "main_idea",
            "prompt": "Is this the main idea or a supporting detail?",
            "hint": "The main idea is what the whole story is mostly about.",
            "explanation": "The main idea is what the story is mostly about. "
                           "The other statements are the details that explain "
                           "it.",
            "match_pairs": [
                {
                    "prompt": "The family helped one another.",
                    "options": ["Main idea", "Supporting detail"],
                    "answer": 0,
                    "explanation": "This is the main idea, because every "
                                   "task in the story shows the family "
                                   "helping one another.",
                },
                {
                    "prompt": "Trexie swept the floor.",
                    "options": ["Main idea", "Supporting detail"],
                    "answer": 1,
                    "explanation": "This is a supporting detail. It explains "
                                   "how the family helped one another.",
                },
                {
                    "prompt": "Maria Gleen arranged the plates.",
                    "options": ["Main idea", "Supporting detail"],
                    "answer": 1,
                    "explanation": "This is a supporting detail. It is one "
                                   "task that shows the family helping one "
                                   "another.",
                },
            ],
        },
        {
            "id": "s1_sim_complete_arranged",
            "type": "complete_sentence",
            "skill": "vocabulary",
            "prompt": "Choose the word that completes the sentence.",
            "sentence": "Maria Gleen ____ the plates on the table.",
            "choices": ["arranged", "watered", "cooperation"],
            "answer": 0,
            "hint": "Which word means put things in order?",
            "explanation": "Arranged means put things in order, and the story "
                           "says Maria Gleen arranged the plates.",
        },
        {
            "id": "s1_sim_complete_watered",
            "type": "complete_sentence",
            "skill": "vocabulary",
            "prompt": "Choose the word that completes the sentence.",
            "sentence": "Jheffe Love ____ the plants.",
            "choices": ["watered", "arranged", "responsibility"],
            "answer": 0,
            "hint": "Which word means gave water to plants?",
            "explanation": "Watered means gave water to plants.",
        },
        {
            "id": "s1_sim_complete_cooperation",
            "type": "complete_sentence",
            "skill": "vocabulary",
            "prompt": "Choose the word that completes the sentence.",
            "sentence": "The family showed ____ by working together.",
            "choices": ["cooperation", "household", "arranged"],
            "answer": 0,
            "hint": "Which word means working together to reach a goal?",
            "explanation": "Cooperation means working together to reach a goal.",
        },
        {
            "id": "s1_sim_explain_the_word",
            "type": "match",
            "skill": "vocabulary",
            "prompt": "Match each word with its meaning.",
            "hint": "Open Word Help if you are not sure.",
            "explanation": "Each word was matched with its own meaning.",
            "match_pairs": [
                {
                    "prompt": "arranged",
                    "options": [
                        "put things in order",
                        "gave water to plants",
                        "working together to reach a goal",
                    ],
                    "answer": 0,
                    "explanation": "Arranged means put things in order.",
                },
                {
                    "prompt": "watered",
                    "options": [
                        "a task or duty that someone should do",
                        "put things in order",
                        "gave water to plants",
                    ],
                    "answer": 2,
                    "explanation": "Watered means gave water to plants.",
                },
                {
                    "prompt": "cooperation",
                    "options": [
                        "gave water to plants",
                        "put things in order",
                        "working together to reach a goal",
                    ],
                    "answer": 2,
                    "explanation": "Cooperation means working together to reach "
                                   "a goal.",
                },
                {
                    "prompt": "household",
                    "options": [
                        "relating to a home and its daily tasks",
                        "working together to reach a goal",
                        "a task or duty that someone should do",
                    ],
                    "answer": 0,
                    "explanation": "Household means relating to a home and its "
                                   "daily tasks.",
                },
                {
                    "prompt": "responsibility",
                    "options": [
                        "put things in order",
                        "a task or duty that someone should do",
                        "gave water to plants",
                    ],
                    "answer": 1,
                    "explanation": "Responsibility is a task or duty that "
                                   "someone should do.",
                },
            ],
        },
    ],
    "game_content": {
        "main_idea_board": {
            "title": "Build the Main Idea",
            "intro": "Find the main idea and attach the details that support "
                     "it.",
            "board_label": "Build the Main Idea",
            "ideas": [
                {
                    "id": "idea_main",
                    "text": "The family helped one another clean their home.",
                    "correct": True,
                },
                {
                    "id": "idea_house",
                    "text": "The family bought a new house.",
                    "correct": False,
                },
                {
                    "id": "idea_school",
                    "text": "The family went to school.",
                    "correct": False,
                },
            ],
            "details": [
                {
                    "id": "detail_swept",
                    "text": "Trexie swept the floor.",
                    "correct": True,
                },
                {
                    "id": "detail_swim",
                    "text": "The family went swimming.",
                    "correct": False,
                },
                {
                    "id": "detail_clothes",
                    "text": "The mother bought new clothes.",
                    "correct": False,
                },
            ],
            "questions": [
                {
                    "id": "s1_game_q1",
                    "prompt": "Choose the best main idea.",
                    "choices": [
                        "The family bought a new house.",
                        "The family helped one another clean their home.",
                        "The family went to school.",
                    ],
                    "answer": 1,
                    "skill": "main_idea",
                    "explanation": "The family helped one another clean their "
                                   "home. That is what the whole story is "
                                   "about.",
                },
                {
                    "id": "s1_game_q2",
                    "prompt": "Which detail supports the main idea?",
                    "choices": [
                        "Trexie swept the floor.",
                        "The family went swimming.",
                        "The mother bought new clothes.",
                    ],
                    "answer": 0,
                    "skill": "detail",
                    "explanation": "Trexie sweeping the floor is one of the "
                                   "tasks that shows the family helping one "
                                   "another.",
                },
                {
                    "id": "s1_game_q3",
                    "prompt": "Who arranged the plates?",
                    "choices": ["Eric", "Maria Gleen", "Jheffe Love"],
                    "answer": 1,
                    "skill": "detail",
                    "explanation": "The story says Maria Gleen arranged the "
                                   "plates on the table.",
                },
                {
                    "id": "s1_game_q4",
                    "prompt": "What does cooperation mean?",
                    "choices": [
                        "Working together",
                        "Working alone all the time",
                        "Leaving a task unfinished",
                    ],
                    "answer": 0,
                    "skill": "vocabulary",
                    "explanation": "Cooperation means working together to "
                                   "reach a goal.",
                },
                {
                    "id": "s1_game_q5",
                    "prompt": "What lesson can learners get from the story?",
                    "choices": [
                        "Only one person should do all the tasks.",
                        "Helping one another can make tasks easier.",
                        "Household tasks are never important.",
                    ],
                    "answer": 1,
                    "skill": "inference",
                    "explanation": "Helping one another can make tasks "
                                   "easier, and the family felt happy after "
                                   "they worked together.",
                },
            ],
        }
    },
}


# ---------------------------------------------------------------- session 2
SESSION_2 = {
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
    "competency": "Identify word meanings, recognize important details, "
                  "identify the main idea, and draw conclusions from "
                  "characters' actions.",
    "competency_chunk": "Identify the meaning of unfamiliar words in a "
                        "literary text, recognize important details, identify "
                        "the main idea, and draw a conclusion based on the "
                        "characters' actions.",
    "learning_objective": "At the end of the session, Grade 4 learners should "
                           "be able to identify the meanings of selected "
                           "words, recognize important details in the story, "
                           "state its main idea, and explain the lesson about "
                           "helping others.",
    "learn_title": "Learn About Helpful Neighbors",
    "learn_intro": "Help learners understand vocabulary and reading "
                   "comprehension skills before reading the story.",
    "learn_body": [
        "Learners tap each vocabulary card, read the meaning, and connect the "
        "word to its illustration.",
    ],
    "designated_game": "word_search",
    "pages": [
        {
            "illustration": "village",
            "text": "One morning, Jio saw an elderly neighbor carrying heavy "
                    "bags.",
        },
        {
            "illustration": "village",
            "text": "He noticed that the neighbor was having difficulty "
                    "walking. Mark Russel and Laica came to help carry the "
                    "bags.",
        },
        {
            "illustration": "village",
            "text": "Katelyn opened the gate, while Andrei Juhneil placed the "
                    "bags on the table.",
        },
        {
            "illustration": "village",
            "text": "The elderly neighbor thanked the children for their "
                    "kindness. They felt happy because they had helped someone "
                    "in their community.",
        },
    ],
    "explore_questions": [
        {
            "id": "s2_q1",
            "type": "multiple_choice",
            "skill": "detail",
            "prompt": "Who noticed the elderly neighbor carrying heavy bags?",
            "choices": ["Jio", "Katelyn", "Andrei Juhneil"],
            "answer": 0,
            "explanation": "Jio noticed the elderly neighbor carrying heavy bags."
        },
        {
            "id": "s2_q2",
            "type": "multiple_choice",
            "skill": "detail",
            "prompt": "What was the neighbor carrying?",
            "choices": ["Heavy bags.", "Books", "Flowers"],
            "answer": 0,
            "explanation": "The neighbor was carrying heavy bags."
        },
        {
            "id": "s2_q3",
            "type": "multiple_choice",
            "skill": "detail",
            "prompt": "Who helped carry the bags?",
            "choices": [
                "Mark Russel and Laica.",
                "Katelyn and Andrei Juhneil.",
                "Jio."
            ],
            "answer": 0,
            "explanation": "Mark Russel and Laica came to help carry the bags."
        },
        {
            "id": "s2_q4",
            "type": "multiple_choice",
            "skill": "detail",
            "prompt": "What did Katelyn do?",
            "choices": [
                "She opened the gate.",
                "She carried the heavy bags.",
                "She placed the bags on the table."
            ],
            "answer": 0,
            "explanation": "Katelyn opened the gate."
        },
        {
            "id": "s2_q5",
            "type": "multiple_choice",
            "skill": "main_idea",
            "prompt": "What is the main idea of the story?",
            "choices": [
                "The children helped their elderly neighbor.",
                "The children went to the market.",
                "The children played inside the house."
            ],
            "answer": 0,
            "explanation": "The children helped their elderly neighbor. That is what the story is about."
        },
        {
            "id": "s2_q6",
            "type": "multiple_choice",
            "skill": "inference",
            "prompt": "What lesson can we learn from the story?",
            "choices": [
                "We should be kind and help others when we can.",
                "We should keep to ourselves and not talk to anyone.",
                "We should hurry home before the sun goes down."
            ],
            "answer": 0,
            "explanation": "We should be kind and help others when we can."
        }
    ],
    "vocabulary": [
        {
            "word": "elderly",
            "meaning": "an older person",
            "filipino": "matanda",
            "cebuano": "tigulang",
            "example": "Jio saw an elderly neighbor carrying heavy bags.",
        },
        {
            "word": "kindness",
            "meaning": "being caring and helpful",
            "filipino": "kabaitan",
            "cebuano": "pagkamaayo",
            "example": "The elderly neighbor thanked the children for their "
                       "kindness.",
        },
        {
            "word": "community",
            "meaning": "people living in the same area",
            "filipino": "pamayanan",
            "cebuano": "komunidad",
            "example": "They had helped someone in their community.",
        },
        {
            "word": "assisted",
            "meaning": "helped someone",
            "filipino": "tinulungan",
            "cebuano": "gitabangan",
            "example": "Mark Russel and Laica came to help carry the bags.",
        },
        {
            "word": "carried",
            "meaning": "held and moved something",
            "filipino": "dinala",
            "cebuano": "gidala",
            "example": "Jio saw an elderly neighbor carrying heavy bags.",
        },
    ],
    "word_help": {
        "and": "a word that joins two things together",
        "jio": "the name of a boy in the story",
        "one": "the number 1",
        "morning": "the early part of the day",
        "saw": "used the eyes to see",
        "an": "a word we use before a sound",
        "elderly": "an older person",
        "neighbor": "a person who lives near you",
        "carrying": "holding and moving something",
        "heavy": "hard to lift, not light",
        "bags": "containers you can carry things in",
        "he": "that boy or man",
        "noticed": "saw and understood",
        "that": "the one we are talking about",
        "was": "is in the past",
        "having": "having",
        "difficulty": "finding something hard",
        "walking": "moving on foot",
        "mark": "the name of a boy in the story",
        "russel": "the second name of Mark",
        "laica": "the name of a girl in the story",
        "came": "moved towards",
        "to": "towards",
        "help": "to do something for someone else",
        "carry": "to hold and move something",
        "katelyn": "the name of a girl in the story",
        "opened": "moved something so it was no longer shut",
        "the": "a word we use before a thing we know",
        "gate": "a door that keeps a place closed",
        "while": "at the same time as",
        "andrei": "the name of a boy in the story",
        "juhneil": "the second name of Andrei",
        "placed": "put down carefully",
        "on": "touching the surface of something",
        "table": "a flat piece of furniture with legs",
        "children": "young people",
        "thanked": "said thank you",
        "for": "because of",
        "their": "belonging to them",
        "kindness": "being caring and helpful",
        "they": "those people",
        "felt": "knew in the body or the heart",
        "happy": "feeling glad",
        "because": "the reason why",
        "had": "did or kept something in the past",
        "helped": "gave help",
        "someone": "a person we do not name",
        "in": "inside or within",
        "community": "people living in the same area",
    },
    "activities": [
        {
            "id": "s2_sim_elderly",
            "type": "multiple_choice",
            "skill": "vocabulary",
            "prompt": "Choose the meaning of elderly.",
            "choices": [
                "A young child",
                "An older person",
                "A school building",
            ],
            "answer": 1,
            "hint": "Look at the Word Help card for elderly.",
            "explanation": "Elderly means an older person.",
        },
        {
            "id": "s2_sim_bags",
            "type": "multiple_choice",
            "skill": "detail",
            "prompt": "Complete the sentence: Jio saw his neighbor carrying "
                      "heavy _____.",
            "choices": ["bags", "books", "flowers"],
            "answer": 0,
            "hint": "What was heavy in the story?",
            "explanation": "The neighbour was carrying heavy bags.",
        },
        {
            "id": "s2_sim_gate",
            "type": "multiple_choice",
            "skill": "detail",
            "prompt": "Who opened the gate?",
            "choices": ["Laica", "Katelyn", "Jio"],
            "answer": 1,
            "hint": "Reread the part about the gate.",
            "explanation": "Katelyn opened the gate.",
        },
        {
            "id": "s2_sim_main_idea",
            "type": "multiple_choice",
            "skill": "main_idea",
            "prompt": "Choose the best main idea.",
            "choices": [
                "The children helped their elderly neighbor.",
                "The children went to the market.",
                "The children played inside the house.",
            ],
            "answer": 0,
            "hint": "What did the children do in the story?",
            "explanation": "The children helped their elderly neighbour. That "
                           "is what the whole story is about.",
        },
        {
            "id": "s2_sim_conclusion",
            "type": "multiple_choice",
            "skill": "inference",
            "prompt": "What can you conclude about the children?",
            "choices": [
                "They are helpful.",
                "They are careless.",
                "They do not care about others.",
            ],
            "answer": 0,
            "hint": "What did the children actually do?",
            "explanation": "They are helpful, because they helped the "
                           "neighbour carry the bags.",
        },
    ],
    "game_content": {
        "word_search": {
            "title": "Word Search - Find the Helpful Words!",
            "intro": "Find each target word in the letter grid, then answer "
                     "the story questions.",
            "grid_size": 10,
            "words": [
                {"word": "KINDNESS", "meaning": "being caring and helpful"},
                {"word": "ELDERLY", "meaning": "an older person"},
                {"word": "COMMUNITY", "meaning": "people living in the same "
                                                 "area"},
                {"word": "ASSISTED", "meaning": "helped someone"},
                {"word": "CARRIED", "meaning": "held and moved something"},
            ],
            "questions": [
                {
                    "id": "s2_game_q1",
                    "prompt": "Who noticed the elderly neighbor?",
                    "choices": [
                        "Jio",
                        "Katelyn",
                        "Andrei Juhneil",
                    ],
                    "answer": 0,
                    "skill": "detail",
                    "explanation": "Jio noticed the elderly neighbour "
                                   "carrying heavy bags.",
                },
                {
                    "id": "s2_game_q2",
                    "prompt": "What does kindness mean?",
                    "choices": [
                        "Being careless",
                        "Being caring and helpful",
                        "Leaving a task unfinished",
                    ],
                    "answer": 1,
                    "skill": "vocabulary",
                    "explanation": "Kindness means being caring and helpful.",
                },
                {
                    "id": "s2_game_q3",
                    "prompt": "What did Mark Russel and Laica do?",
                    "choices": [
                        "They opened the gate.",
                        "They placed the bags on the table.",
                        "They helped carry the bags.",
                    ],
                    "answer": 2,
                    "skill": "detail",
                    "explanation": "Mark Russel and Laica helped carry the "
                                   "bags.",
                },
                {
                    "id": "s2_game_q4",
                    "prompt": "What is the main idea of the story?",
                    "choices": [
                        "The children helped their elderly neighbor.",
                        "The children went to the market.",
                        "The children played inside the house.",
                    ],
                    "answer": 0,
                    "skill": "main_idea",
                    "explanation": "The children helped their elderly "
                                   "neighbour, and that is what the story is "
                                   "about.",
                },
                {
                    "id": "s2_game_q5",
                    "prompt": "What lesson does the story teach?",
                    "choices": [
                        "We should help others and show kindness.",
                        "Heavy bags are easy to carry alone.",
                        "We should not speak to our neighbours.",
                    ],
                    "answer": 0,
                    "skill": "inference",
                    "explanation": "The story teaches us to help others and "
                                   "show kindness.",
                },
            ],
        }
    },
}


# ---------------------------------------------------------------- session 3
SESSION_3 = {
    "id": 3,
    "session": 3,
    "title": "A Sunday Visit",
    "location": "The church",
    "environment": "church",
    "illustration": "church",
    "map_note": "Where order is learned",
    "map_position": {"x": 0.33, "y": 0.30},
    "is_placeholder": False,
    "content_ready": True,
    "content_status": "ready",
    "required_score": 0.8,
    "description": "Three children visit the church and help an older visitor.",
    "competency": "Identify key details and arrange events in sequence, "
                  "including beginning, middle, and ending.",
    "competency_chunk": "Identify key details and arrange the events of a "
                        "literary text in the correct sequence using the "
                        "beginning, middle, and ending of the story.",
    "learning_objective": "At the end of the session, Grade 4 learners should "
                           "be able to identify important story events, "
                           "arrange illustrated events in chronological order, "
                           "and explain the lesson about respect and helping "
                           "others.",
    "learn_title": "Learn About Story Sequence",
    "learn_intro": "Teach learners how to recognize the order of events in a "
                   "story.",
    "learn_body": [
        "Learners examine sample pictures and identify which event happens "
        "first and which follows.",
        "Events happen in an order: first, next, then, and finally.",
    ],
    "designated_game": "picture_order",
    "pages": [
        {
            "illustration": "church",
            "text": "One Sunday, John Marco, Rigie, and Reonah visited the "
                    "church.",
        },
        {
            "illustration": "church",
            "text": "Sweet reminded them to speak quietly and show respect for "
                    "the people inside.",
        },
        {
            "illustration": "church",
            "text": "During their visit, they saw an older visitor looking for "
                    "a seat. Meldred kindly helped the visitor find a place to "
                    "sit.",
        },
        {
            "illustration": "church",
            "text": "The visitor thanked Meldred, and the children continued "
                    "their visit peacefully.",
        },
    ],
    "explore_questions": [
        {
            "id": "s3_q1",
            "type": "multiple_choice",
            "skill": "detail",
            "prompt": "Where did John Marco, Rigie, and Reonah go?",
            "choices": [
                "They went to the church.",
                "They went to the market.",
                "They went to the river."
            ],
            "answer": 0,
            "explanation": "They went to the church."
        },
        {
            "id": "s3_q2",
            "type": "multiple_choice",
            "skill": "detail",
            "prompt": "Who reminded the children to speak quietly?",
            "choices": ["Sweet", "Meldred", "John Marco"],
            "answer": 0,
            "explanation": "Sweet reminded them to speak quietly and show respect for the people inside."
        },
        {
            "id": "s3_q3",
            "type": "multiple_choice",
            "skill": "detail",
            "prompt": "What did the children see during their visit?",
            "choices": [
                "An older visitor looking for a seat.",
                "A basket of vegetables.",
                "A boat on the river."
            ],
            "answer": 0,
            "explanation": "They saw an older visitor looking for a seat."
        },
        {
            "id": "s3_q4",
            "type": "multiple_choice",
            "skill": "detail",
            "prompt": "Who helped the older visitor?",
            "choices": ["Meldred", "Sweet", "The visitor"],
            "answer": 0,
            "explanation": "Meldred kindly helped the visitor find a place to sit."
        },
        {
            "id": "s3_q5",
            "type": "multiple_choice",
            "skill": "ordering",
            "prompt": "What happened after Meldred helped the visitor?",
            "choices": [
                "The visitor thanked Meldred.",
                "The children left the church.",
                "Sweet spoke loudly."
            ],
            "answer": 0,
            "explanation": "The visitor thanked Meldred, and the children continued their visit peacefully."
        },
        {
            "id": "s3_q6",
            "type": "multiple_choice",
            "skill": "inference",
            "prompt": "What lesson can we learn from the story?",
            "choices": [
                "We should respect others and help people who need assistance.",
                "We should always run inside the church.",
                "We should never speak to older people."
            ],
            "answer": 0,
            "explanation": "We should respect others and help people who need assistance."
        }
    ],
    "vocabulary": [
        {
            "word": "respect",
            "meaning": "treating others with care",
            "filipino": "paggalang",
            "cebuano": "pagtahod",
            "example": "Sweet reminded them to speak quietly and show respect "
                       "for the people inside.",
        },
        {
            "word": "visitor",
            "meaning": "someone who comes to a place",
            "filipino": "bisita",
            "cebuano": "bisita",
            "example": "They saw an older visitor looking for a seat.",
        },
        {
            "word": "politely",
            "meaning": "in a respectful way",
            "filipino": "nang magalang",
            "cebuano": "sa matinahurong paagi",
            "example": "Meldred kindly helped the visitor find a place to sit.",
        },
        {
            "word": "quietly",
            "meaning": "without making much noise",
            "filipino": "nang tahimik",
            "cebuano": "sa hilom nga paagi",
            "example": "Sweet reminded them to speak quietly.",
        },
        {
            "word": "guided",
            "meaning": "showed someone where to go",
            "filipino": "ginabayan",
            "cebuano": "gigiyahan",
            "example": "Meldred kindly helped the visitor find a place to sit.",
        },
    ],
    "word_help": {
        "a": "a word we use before one thing",
        "children": "young people",
        "they": "those people",
        "one": "the number 1",
        "sunday": "the day of the week that comes after Saturday",
        "john": "the name of a boy in the story",
        "marco": "the second name of John",
        "rigie": "the name of a girl in the story",
        "and": "a word that joins two things together",
        "reonah": "the name of a girl in the story",
        "visited": "went to see a place",
        "the": "a word we use before a thing we know",
        "church": "the building where people worship",
        "sweet": "the name of a girl in the story",
        "reminded": "told someone to remember something",
        "them": "those people",
        "to": "towards",
        "speak": "to say words",
        "quietly": "without making much noise",
        "and": "a word that joins two things together",
        "show": "to let others see",
        "respect": "treating others with care",
        "for": "because of",
        "the": "a word we use before a thing we know",
        "people": "human beings",
        "inside": "in the inner part",
        "during": "while something is happening",
        "their": "belonging to them",
        "visit": "a time of going to see a place",
        "saw": "used the eyes to see",
        "an": "a word we use before a sound",
        "older": "more years old",
        "visitor": "someone who comes to a place",
        "looking": "trying to find something",
        "for": "because of",
        "seat": "a place to sit",
        "meldred": "the name of a child in the story",
        "kindly": "in a gentle and helpful way",
        "helped": "gave help",
        "the": "a word we use before a thing we know",
        "find": "to look for and get",
        "place": "a spot or position",
        "sit": "to rest on a seat",
        "thanked": "said thank you",
        "continued": "kept going",
        "peacefully": "calmly and without trouble",
    },
    "activities": [
        {
            "id": "s3_sim_order",
            "type": "ordering",
            "skill": "ordering",
            "prompt": "Arrange these events in the correct order.",
            "hint": "What happened first, next, then and finally?",
            "explanation": "The children visited the church, then Sweet "
                           "reminded them, then Meldred helped the visitor, "
                           "and last the visitor thanked Meldred.",
            "items": [
                "The children visited the church.",
                "Sweet reminded the children to speak quietly.",
                "Meldred helped the older visitor find a seat.",
                "The visitor thanked Meldred.",
            ],
        },
        {
            "id": "s3_sim_first",
            "type": "multiple_choice",
            "skill": "ordering",
            "prompt": "Which event happened first?",
            "choices": [
                "The children visited the church.",
                "Sweet reminded the children to speak quietly.",
                "Meldred helped the older visitor find a seat.",
            ],
            "answer": 0,
            "hint": "Think about where the story begins.",
            "explanation": "The children visited the church. That is the "
                           "beginning of the story.",
        },
        {
            "id": "s3_sim_after_reminder",
            "type": "multiple_choice",
            "skill": "ordering",
            "prompt": "Which event happened after Sweet's reminder?",
            "choices": [
                "The children visited the church.",
                "Meldred helped the older visitor find a seat.",
                "The visitor thanked Meldred.",
            ],
            "answer": 1,
            "hint": "What did they do after Sweet spoke to them?",
            "explanation": "Meldred helped the older visitor find a seat.",
        },
        {
            "id": "s3_sim_last",
            "type": "multiple_choice",
            "skill": "ordering",
            "prompt": "Which event happened last?",
            "choices": [
                "The children visited the church.",
                "Sweet reminded the children to speak quietly.",
                "The visitor thanked Meldred.",
            ],
            "answer": 2,
            "hint": "Think about the ending of the story.",
            "explanation": "The visitor thanked Meldred. That is the ending.",
        },
        {
            "id": "s3_sim_why",
            "type": "multiple_choice",
            "skill": "inference",
            "prompt": "Why is it important to arrange events correctly?",
            "choices": [
                "It helps us understand what happened in the story.",
                "It makes the story longer.",
                "It is not important at all.",
            ],
            "answer": 0,
            "hint": "Think about what order helps a reader.",
            "explanation": "It helps us understand what happened in the "
                           "story.",
        },
    ],
    "game_content": {
        "picture_order": {
            "title": "Put the Pictures in Order - A Sunday Visit!",
            "intro": "Place the four pictures in the order they happened, from "
                     "first to last.",
            "cards": [
                {
                    "id": "pic_a",
                    "label": "A",
                    "text": "John Marco, Rigie, and Reonah arrive at the "
                            "church.",
                    "illustration": "church",
                },
                {
                    "id": "pic_b",
                    "label": "B",
                    "text": "Sweet reminds the children to speak quietly.",
                    "illustration": "church",
                },
                {
                    "id": "pic_c",
                    "label": "C",
                    "text": "Meldred helps an older visitor find a seat.",
                    "illustration": "church",
                },
                {
                    "id": "pic_d",
                    "label": "D",
                    "text": "The visitor thanks Meldred, and the children "
                            "continue their visit peacefully.",
                    "illustration": "church",
                },
            ],
            "questions": [
                {
                    "id": "s3_game_q1",
                    "prompt": "What happened first in the story?",
                    "choices": [
                        "The children visited the church.",
                        "Sweet reminded them to speak quietly.",
                        "Meldred helped the older visitor.",
                    ],
                    "answer": 0,
                    "skill": "ordering",
                    "explanation": "The children visited the church first.",
                },
                {
                    "id": "s3_game_q2",
                    "prompt": "Who reminded the children to speak quietly?",
                    "choices": ["Sweet", "Meldred", "John Marco"],
                    "answer": 0,
                    "skill": "detail",
                    "explanation": "Sweet reminded the children to speak "
                                   "quietly and show respect.",
                },
                {
                    "id": "s3_game_q3",
                    "prompt": "What did Meldred do?",
                    "choices": [
                        "Meldred helped an older visitor find a seat.",
                        "Meldred opened the church gate.",
                        "Meldred went home.",
                    ],
                    "answer": 0,
                    "skill": "detail",
                    "explanation": "Meldred helped an older visitor find a "
                                   "seat.",
                },
                {
                    "id": "s3_game_q4",
                    "prompt": "What happened after Meldred helped the visitor?",
                    "choices": [
                        "The visitor thanked Meldred.",
                        "The children left the church.",
                        "Sweet spoke loudly.",
                    ],
                    "answer": 0,
                    "skill": "ordering",
                    "explanation": "The visitor thanked Meldred, and the "
                                   "children continued their visit peacefully.",
                },
                {
                    "id": "s3_game_q5",
                    "prompt": "What lesson does the story teach?",
                    "choices": [
                        "We should respect others and help people who need "
                        "assistance.",
                        "We should always run inside the church.",
                        "We should never speak to older people.",
                    ],
                    "answer": 0,
                    "skill": "inference",
                    "explanation": "The story teaches us to respect others "
                                   "and to help people who need assistance.",
                },
            ],
        }
    },
}


# ------------------------------------------------------- sessions 4 to 8
# The session-flow document gives the competency, the LEARN title, the story
# title, the number of comprehension questions, the SIMULATE activities and
# the PLAY game for these sessions. The story passages and the answer keys
# have not been supplied, so the content slots stay empty and are marked
# `awaiting_source`. Nothing here is invented.

PENDING = {
    4: {
        "title": "The Helpful Classmates",
        "location": "The classroom",
        "environment": "school",
        "illustration": "school",
        "map_note": "Where clues hide",
        "map_position": {"x": 0.70, "y": 0.425},
        "competency": "Identify the main idea and supporting details; use "
                      "context clues and multilingual support to understand "
                      "unfamiliar words.",
        "learn_title": "Learn About Context Clues",
        "learn_intro": "Use context clues to work out the meaning of a word "
                       "you do not know yet.",
        "question_count": 5,
        "simulate": [
            "Find the context clue.",
            "Main idea or supporting detail?",
            "Reread and select the relevant information.",
        ],
        "game": "word_hunt",
        "game_title": "Word Hunt",
    },
    5: {
        "title": "Our School Garden",
        "location": "The school garden",
        "environment": "garden",
        "illustration": "garden",
        "map_note": "Where words grow",
        "map_position": {"x": 0.32, "y": 0.55},
        "competency": "Identify the main idea and key details; sequence "
                      "actions; understand vocabulary about a school "
                      "experience.",
        "learn_title": "Learn About Our School Garden",
        "learn_intro": "Read about the school garden, and learn the words "
                       "that describe it.",
        "question_count": 5,
        "simulate": [
            "Put the garden steps in order.",
            "Match the vocabulary word.",
            "Find the supporting detail.",
        ],
        "game": "word_garden",
        "game_title": "Grow the Word Garden",
    },
    6: {
        "title": "The Safe Road",
        "location": "The road to school",
        "environment": "road",
        "illustration": "road",
        "map_note": "Where safety is learned",
        "map_position": {"x": 0.68, "y": 0.675},
        "competency": "Understand vocabulary in context; identify key details "
                      "and event order; interpret actions and decisions, "
                      "including problem and solution.",
        "learn_title": "Learn About Road Safety",
        "learn_intro": "Learn the words that describe staying safe on the "
                       "road.",
        "question_count": 5,
        "simulate": [
            "Arrange the sentence.",
            "Complete the sentence.",
            "Match an action with its purpose.",
        ],
        "game": "sentence_builder",
        "game_title": "Tap to Make a Sentence",
    },
    7: {
        "title": "Helping Our Barangay",
        "location": "The barangay hall",
        "environment": "barangay",
        "illustration": "barangay",
        "map_note": "Where neighbours help",
        "map_position": {"x": 0.33, "y": 0.80},
        "competency": "Identify the main idea and key details; understand "
                      "vocabulary; draw conclusions about community "
                      "cooperation.",
        "learn_title": "Learn About Helping Our Barangay",
        "learn_intro": "Learn the words that describe helping in your own "
                       "community.",
        "question_count": 5,
        "simulate": [
            "Match a person with an action.",
            "Choose the supporting detail.",
            "Practise vocabulary in context.",
        ],
        "game": "mission_board",
        "game_title": "Barangay Mission Board",
    },
    8: {
        "title": "Learning About Our Place",
        "location": "Our place",
        "environment": "landmark",
        "illustration": "landmark",
        "map_note": "Where we belong",
        "map_position": {"x": 0.67, "y": 0.92},
        "competency": "Identify the main idea and key details; draw "
                      "conclusions; use vocabulary support to understand a "
                      "story about a local community.",
        "learn_title": "Learn About Our Place",
        "learn_intro": "Learn the words that describe the place where we live.",
        "question_count": 5,
        "simulate": [
            "Identify the main idea and supporting details.",
            "Identify a relevant detail.",
            "Complete a vocabulary sentence.",
            "Draw a conclusion.",
        ],
        "game": "treasure_quest",
        "game_title": "The Story Treasure Quest",
    },
}

for number, spec in PENDING.items():
    data = {
        "id": number,
        "session": number,
        "title": spec["title"],
        "location": spec["location"],
        "environment": spec["environment"],
        "illustration": spec["illustration"],
        "map_note": spec["map_note"],
        "map_position": spec["map_position"],
        "is_placeholder": True,
        "content_ready": False,
        "content_status": "awaiting_source",
        "content_note": "The story passage, the {} comprehension questions and "
                        "their answer key for this session have not been "
                        "supplied yet. The session is registered and its PLAY "
                        "game is built, and it will open as soon as the "
                        "source material arrives.".format(
                            spec["question_count"]),
        "required_score": 0.8,
        "description": "The session flow for this story is ready. Its own "
                       "text is still on the way.",
        "competency": spec["competency"],
        "learn_title": spec["learn_title"],
        "learn_intro": spec["learn_intro"],
        "learn_body": [],
        "designated_game": spec["game"],
        "expected_question_count": spec["question_count"],
        "expected_simulate": spec["simulate"],
        "explore_questions": [],
        "pages": [],
        "vocabulary": [],
        "word_help": {},
        "activities": [],
        "game_content": {},
    }
    write(f"session_{number:02d}.json", data)

write("session_01.json", SESSION_1)
write("session_02.json", SESSION_2)
write("session_03.json", SESSION_3)
