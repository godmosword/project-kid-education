#!/usr/bin/env python3
"""從 content/zhuyin 與 content/episodes 產生正反例。CI 會再跑一次並要求 git diff 乾淨。"""

from __future__ import annotations

import json
import shutil
from copy import deepcopy
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
CONTENT = ROOT / "content" / "zhuyin"
EPISODES = ROOT / "content" / "episodes"
FIXTURES = Path(__file__).resolve().parent


def load(name: str, folder: Path = CONTENT) -> dict:
    return json.loads((folder / name).read_text(encoding="utf-8"))


def dump(path: Path, data: object) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    if isinstance(data, str):
        path.write_text(data, encoding="utf-8")
    else:
        path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def write_case(kind: str, name: str, files: dict[str, object], codes: list[str] | None) -> None:
    folder = FIXTURES / kind / name
    if folder.exists():
        shutil.rmtree(folder)
    folder.mkdir(parents=True)
    for filename, data in files.items():
        dump(folder / filename, data)
    if codes is not None:
        dump(folder / "expected.json", {"codes": codes})


def course_files() -> dict[str, dict]:
    # 正反例只用前三站：規則和站數無關，加新站時不必重產所有正反例。
    index = load("index.json", EPISODES)
    index["episodes"] = index["episodes"][:3]
    return {
        "symbols.json": load("symbols.json"),
        "level_1_symbols.json": load("level_1_symbols.json"),
        "level_2_tones.json": load("level_2_tones.json"),
        "level_3_spelling.json": load("level_3_spelling.json"),
        "level_4_mixed.json": load("level_4_mixed.json"),
        "index.json": index,
        "ep-06.json": load("ep-06.json", EPISODES),
        "st-02.json": load("st-02.json", EPISODES),
        "st-03.json": load("st-03.json", EPISODES),
    }


# ep-6 改成找注音之前的題目。`word`、`initial` 題型仍受支援，用它產生這兩種題型的正反例。
WORD_ROUNDS = [
    {"id": "r1", "prompt": "word", "target": "w_jiuhuche", "options": ["car_ambulance_anan", "car_bus_blue"]},
    {"id": "r2", "prompt": "initial", "target": "w_bashi", "spoken_prefix": "巴士的",
     "options": ["car_bus_blue", "car_tricycle", "car_excavator_dongdong"]},
    {"id": "r3", "prompt": "word", "target": "w_watuji",
     "options": ["car_excavator_dongdong", "car_ambulance_anan", "car_racer_red"]},
    {"id": "r4", "prompt": "initial", "target": "w_sanlunche", "spoken_prefix": "三輪車的",
     "options": ["car_tricycle", "car_bus_blue", "car_ambulance_anan"]},
]


def main() -> None:
    for child in list(FIXTURES.glob("valid/*")) + list(FIXTURES.glob("invalid/*")):
        if child.is_dir():
            shutil.rmtree(child)

    base = course_files()
    write_case("valid", "base", base, None)

    word_base = deepcopy(base)
    # 只留 ep-6：後面的站靠它的找注音題先教過聲母。
    word_base["index.json"]["episodes"] = ["ep_06"]
    del word_base["st-02.json"], word_base["st-03.json"]
    word_base["ep-06.json"]["stages"]["find_car"]["rounds"] = deepcopy(WORD_ROUNDS)
    write_case("valid", "word_rounds", word_base, None)

    missing = deepcopy(base)
    missing["symbols.json"]["symbols"] = missing["symbols.json"]["symbols"][:-1]
    write_case("invalid", "missing_symbol", missing, ["R-COUNT"])

    unknown = deepcopy(base)
    unknown["level_1_symbols.json"]["lessons"][0]["activities"][0]["symbol_id"] = "sym_missing"
    write_case("invalid", "unknown_symbol_ref", unknown, ["R-REF"])

    bad_key = deepcopy(base)
    bad_key["symbols.json"]["symbols"][0]["audio_key"] = "Zhuyin-B"
    write_case("invalid", "bad_audio_key", bad_key, ["R-PATTERN"])

    spell = deepcopy(base)
    spell["level_3_spelling.json"]["lessons"][1]["activities"][0]["parts"] = ["sym_o", "sym_u", "sym_g"]
    spell["level_3_spelling.json"]["lessons"][1]["activities"][0]["correct_order"] = ["sym_o", "sym_u", "sym_g"]
    write_case("invalid", "wrong_spell_order", spell, ["R-SPELL"])

    unlock = deepcopy(base)
    unlock["level_2_tones.json"]["unlock_requires"] = ["lvl9_missing"]
    write_case("invalid", "missing_unlock", unlock, ["R-UNLOCK"])

    banned = deepcopy(base)
    banned["level_1_symbols.json"]["lessons"][0]["title"] = "答錯了"
    write_case("invalid", "banned_word", banned, ["R-BANNED-WORD"])

    extra = deepcopy(base)
    extra["symbols.json"]["unexpected"] = True
    write_case("invalid", "unknown_field", extra, ["R-CLOSED"])

    dup = deepcopy(base)
    dup["symbols.json"]["symbols"][1]["id"] = "sym_b"
    write_case("invalid", "duplicate_id", dup, ["R-DUP-ID", "R-REF"])

    missing_ref = deepcopy(word_base)
    missing_ref["ep-06.json"]["stages"]["find_car"]["rounds"][0]["target"] = "w_missing"
    write_case("invalid", "episode_missing_ref", missing_ref, ["R-EP-OPTIONS", "R-EP-REF"])

    bad_options = deepcopy(word_base)
    bad_options["ep-06.json"]["stages"]["find_car"]["rounds"][0]["options"] = ["car_bus_blue", "car_tricycle"]
    write_case("invalid", "episode_bad_options", bad_options, ["R-EP-OPTIONS"])

    same_initial = deepcopy(word_base)
    same_initial["ep-06.json"]["stages"]["find_car"]["rounds"][3]["options"] = [
        "car_tricycle", "car_racer_red", "car_bus_blue",
    ]
    write_case("invalid", "episode_same_initial", same_initial, ["R-EP-INITIAL"])

    def symbol_case(name: str, codes: list[str], **change) -> None:
        files = deepcopy(base)
        files["ep-06.json"]["stages"]["find_car"]["rounds"][0].update(change)
        write_case("invalid", f"symbol_{name}", files, codes)

    symbol_case("unknown", ["R-EP-REF"], options=["sym_missing", "sym_b"])
    symbol_case("repeated_option", ["R-EP-OPTIONS"], options=["sym_b", "sym_b"])
    symbol_case("answer_missing", ["R-EP-OPTIONS"], options=["sym_h", "sym_d"])
    symbol_case("spoken_prefix", ["R-CLOSED"], spoken_prefix="巴士的")

    glyph_tts = deepcopy(base)
    glyph_tts["ep-06.json"]["words"][0]["tts_text"] = "ㄐ"
    write_case("invalid", "episode_tts_glyph", glyph_tts, ["R-EP-TTS"])

    extra_episode = deepcopy(base)
    extra_episode["ep-06.json"]["unexpected"] = True
    write_case("invalid", "episode_unknown_field", extra_episode, ["R-CLOSED", "R-EP-REF"])

    def merge_case(name: str, codes: list[str], change) -> None:
        files = deepcopy(base)
        episode = files["ep-06.json"]
        change(episode, episode["stages"]["merge_cars"]["rounds"])
        write_case("invalid", f"merge_{name}", files, codes)

    merge_case("missing_syllable", ["R-EP-REF"], lambda ep, rounds: rounds[0].update(syllable="syl_missing"))
    merge_case("initial_not_initial", ["R-EP-MERGE"], lambda ep, rounds: rounds[0].update(initial_car="sym_o"))
    merge_case("final_is_initial", ["R-EP-MERGE"], lambda ep, rounds: rounds[0].update(final_car="sym_p"))
    merge_case("parts_mismatch", ["R-EP-SPELL"], lambda ep, rounds: ep["syllables"][0].update(zhuyin="ㄅㄜ"))
    merge_case("cars_mismatch", ["R-EP-SPELL"], lambda ep, rounds: rounds[0].update(final_car="sym_e"))
    merge_case("tts_glyph", ["R-EP-TTS"], lambda ep, rounds: ep["syllables"][0].update(tts_text="ㄅㄚ"))
    merge_case("duplicate_round", ["R-DUP-ID"], lambda ep, rounds: rounds[1].update(id="m1"))
    merge_case("first_has_distractor", ["R-EP-MERGE"], lambda ep, rounds: rounds[0].update(distractors=["sym_e"]))
    merge_case("missing_distractor", ["R-EP-MERGE"], lambda ep, rounds: rounds[1].pop("distractors"))
    merge_case("distractor_is_answer", ["R-EP-MERGE"], lambda ep, rounds: rounds[1].update(distractors=["sym_e"]))
    merge_case("unknown_distractor", ["R-EP-REF"], lambda ep, rounds: rounds[1].update(distractors=["sym_missing"]))

    def station_case(name: str, codes: list[str], change) -> None:
        files = deepcopy(base)
        change(files)
        write_case("invalid", f"station_{name}", files, codes)

    station_case("distractor_not_taught", ["R-EP-ORDER"],
                 lambda files: files["st-02.json"]["stages"]["merge_cars"]["rounds"][1].update(distractors=["sym_o"]))
    station_case("wrong_order", ["R-EP-ORDER"], lambda files: files["index.json"].update(episodes=["ep_06", "st_03", "st_02"]))
    station_case("word_round_without_words", ["R-EP-OPTIONS", "R-EP-ORDER", "R-EP-REF"],
                 lambda files: files["st-03.json"]["stages"]["find_car"]["rounds"][0].update(prompt="word", target="w_missing"))

    def add_merge_word_copy(files, source_file, target_file, word_id, round_index=0):
        source = files[source_file]
        target = files[target_file]
        word = deepcopy(next(w for w in source["words"] if w["id"] == word_id))
        target["words"].append(word)
        target["stages"]["merge_cars"]["rounds"][round_index]["word"] = word_id
        return word

    shared = deepcopy(base)
    add_merge_word_copy(shared, "st-03.json", "st-02.json", "w_shubao")
    write_case("valid", "summon_shared_word", shared, None)

    bad_id = deepcopy(base)
    for w in bad_id["st-02.json"]["words"]:
        if w["id"] == "w_laba":
            w["id"] = "laba"
    bad_id["st-02.json"]["stages"]["merge_cars"]["rounds"][0]["word"] = "laba"
    write_case("invalid", "summon_bad_word_id", bad_id, ["R-EP-SUMMON"])

    conflict = deepcopy(base)
    copied = add_merge_word_copy(conflict, "st-03.json", "st-02.json", "w_shubao")
    copied["text"] = "書包袋"
    write_case("invalid", "summon_conflicting_word", conflict, ["R-EP-SUMMON"])

    duplicate_text = deepcopy(base)
    copied = add_merge_word_copy(duplicate_text, "st-03.json", "st-02.json", "w_shubao")
    copied["id"] = "w_shubao_two"
    duplicate_text["st-02.json"]["stages"]["merge_cars"]["rounds"][0]["word"] = "w_shubao_two"
    write_case("invalid", "summon_duplicate_text", duplicate_text, ["R-EP-SUMMON"])

    print("wrote fixtures")


if __name__ == "__main__":
    main()
