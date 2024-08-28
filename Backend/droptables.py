from app.database import engine, Base
from app.models import WordsSheet1, WordsSheet2, WordsSheet3, WordsSheet4, WordsSheet5

def drop_all_tables():
    # Drop all tables defined in the Base metadata
    Base.metadata.drop_all(bind=engine)
    print("Dropped all tables.")

if __name__ == "__main__":
    drop_all_tables()
