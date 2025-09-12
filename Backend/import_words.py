import pandas as pd
from sqlalchemy.orm import Session
from app.database import SessionLocal, engine
from app.models import WordsSheet1, WordsSheet2, WordsSheet3, WordsSheet4, WordsSheet5
from app.database import Base
from io import StringIO

def read_csv_robust(path):
    """
    Try a sequence of encodings and parsing engines. If all fail,
    read bytes and decode with errors='replace' and parse from a StringIO.
    """
    encodings = ['utf-8', 'utf-8-sig', 'cp1252', 'latin-1']
    for enc in encodings:
        try:
            # engine='python' is more permissive for weird CSVs (slower but safer)
            return pd.read_csv(path, encoding=enc, engine='python')
        except Exception:
            pass

    # Last resort: decode bytes with replacement and load from string
    with open(path, 'rb') as f:
        raw = f.read()
    try:
        text = raw.decode('utf-8', errors='replace')
    except Exception:
        text = raw.decode('latin-1', errors='replace')
    return pd.read_csv(StringIO(text), engine='python')


def load_words_from_csv(file_path, db, table_class):
    df = read_csv_robust(file_path)
    print(f"Loaded {file_path} — columns: {df.columns.tolist()} (rows: {len(df)})")

    # Normalize column names (strip whitespace)
    df.columns = [c.strip() for c in df.columns]

    # If there's a WORD column, split safely into word + part_of_speech
    if 'WORD' in df.columns:
        parts = df['WORD'].astype(str).str.split(',', n=1, expand=True)
        df['word'] = parts[0].str.strip()
        df['part_of_speech'] = parts[1].fillna('').str.strip()
    else:
        # try fallback column names (lowercase etc.)
        if 'word' in df.columns:
            df['word'] = df['word'].astype(str).str.strip()
            df['part_of_speech'] = df.get('part_of_speech', '').astype(str)
        else:
            raise ValueError(f"No WORD column found in {file_path}. Columns: {df.columns.tolist()}")

    # Normalize expected columns (case-insensitive search)
    cols_upper = {c.upper(): c for c in df.columns}
    def col(name):
        return cols_upper.get(name.upper())

    serial_col = col('SERIALNO')
    meaning_col = col('MEANING')
    origin_col = col('ORIGIN')
    sentence_col = col('SENTENCE')

    if not all([serial_col, meaning_col, origin_col, sentence_col]):
        print("Missing one of the required columns: SERIALNO, MEANING, ORIGIN, SENTENCE")
        print("Found:", df.columns.tolist())
        return  # bail out early (or raise, depending on how you want to handle)

    # Ensure USED column exists and is boolean
    if 'USED' not in df.columns:
        df['USED'] = False
    df['USED'] = df['USED'].fillna(False).astype(bool)

    for _, row in df.iterrows():
        # Safely pull values (strip & coerce types)
        serial = row[serial_col]
        word = (row.get('word') or '').strip()
        pos = (row.get('part_of_speech') or '').strip()
        meaning = row[meaning_col]
        origin = row[origin_col]
        sentence = row[sentence_col]
        used = bool(row['USED'])

        word_entry = table_class(
            serial_no=serial,
            word=word,
            part_of_speech=pos,
            meaning=meaning,
            origin=origin,
            sentence=sentence,
            used=used
        )
        db.add(word_entry)

    db.commit()


def main():
    Base.metadata.create_all(bind=engine)
    db = SessionLocal()

    load_words_from_csv("sheet1.csv", db, WordsSheet1)
    load_words_from_csv("sheet2.csv", db, WordsSheet2)
    load_words_from_csv("sheet3.csv", db, WordsSheet3)
    load_words_from_csv("sheet4.csv", db, WordsSheet4)
    load_words_from_csv("sheet5.csv", db, WordsSheet5)

    db.close()


if __name__ == "__main__":
    main()
