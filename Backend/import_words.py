import pandas as pd
from sqlalchemy.orm import Session
from app.database import SessionLocal, engine, Base
from app.models import WordsSheet1, WordsSheet2, WordsSheet3, WordsSheet4, WordsSheet5

# Function to load words from a CSV file into the database
def load_words_from_csv(file_path, db, table_class):
    df = pd.read_csv(file_path)
    print(f"Columns in {file_path}: {df.columns.tolist()}")

    df['USED'] = False  # Ensure that all words are marked as not used initially

    for index, row in df.iterrows():
        if 'SERIALNO' in df.columns and 'WORD' in df.columns and 'MEANING' in df.columns and 'ORIGIN' in df.columns and 'SENTENCE' in df.columns:
            word = table_class(
                serial_no=row['SERIALNO'],
                word=row['WORD'],
                meaning=row['MEANING'],
                origin=row['ORIGIN'],
                sentence=row['SENTENCE'],
                used=False
            )
            db.add(word)  # Add the word to the session

    db.commit()  # Commit all changes to the database

def main():
    # Create tables in the database if they don't already exist
    Base.metadata.create_all(bind=engine)

    # Initialize a session with the database
    db = SessionLocal()

    # Load words from CSV files into the corresponding tables
    load_words_from_csv("sheet1.csv", db, WordsSheet1)
    load_words_from_csv("sheet2.csv", db, WordsSheet2)
    load_words_from_csv("sheet3.csv", db, WordsSheet3)
    load_words_from_csv("sheet4.csv", db, WordsSheet4)
    load_words_from_csv("sheet5.csv", db, WordsSheet5)

    # Close the session
    db.close()

if __name__ == "__main__":
    main()
