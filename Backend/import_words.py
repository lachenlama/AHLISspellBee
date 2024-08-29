import pandas as pd
from sqlalchemy.orm import Session
from app.database import SessionLocal, engine
from app.models import WordsSheet1, WordsSheet2, WordsSheet3, WordsSheet4, WordsSheet5
from app.database import Base

# Function to load words from a CSV file into the database
def load_words_from_csv(file_path, db, table_class):
    df = pd.read_csv(file_path)
    print(f"Columns in {file_path}: {df.columns.tolist()}")

    # Splitting the 'WORD' column into 'word' and 'part_of_speech'
    df[['word', 'part_of_speech']] = df['WORD'].str.split(',', n=1, expand=True)

    df['USED'] = False

    for index, row in df.iterrows():
        # Ensure word and part_of_speech are not None and strip any extra whitespace
        word = row['word'].strip() if row['word'] else ''
        part_of_speech = row['part_of_speech'].strip() if pd.notna(row['part_of_speech']) else ''

        if 'SERIALNO' in df.columns and 'word' in df.columns and 'MEANING' in df.columns and 'ORIGIN' in df.columns and 'SENTENCE' in df.columns:
            word_entry = table_class(
                serial_no=row['SERIALNO'],
                word=word,
                part_of_speech=part_of_speech,
                meaning=row['MEANING'],
                origin=row['ORIGIN'],
                sentence=row['SENTENCE'],
                used=row['USED']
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
