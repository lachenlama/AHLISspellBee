from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.database import get_db
from app.models import WordsSheet1, WordsSheet2, WordsSheet3, WordsSheet4, WordsSheet5
import random

router = APIRouter()

# Helper function to fetch a random word from the specified table
def fetch_random_word(table_class, db: Session):
    words = db.query(table_class).filter_by(used=False).all()  # Get all unused words
    if words:
        word = random.choice(words)  # Randomly select a word
        word.used = True  # Mark the word as used
        db.commit()  # Commit the change to the database
        return word
    return None  # No more unused words available

@router.post("/reset_words")
def reset_words(db: Session = Depends(get_db)):
    sheets = [WordsSheet1, WordsSheet2, WordsSheet3, WordsSheet4, WordsSheet5]
    for sheet in sheets:
        db.query(sheet).update({"used": False})
    db.commit()
    return {"message": "All words have been reset."}

# Endpoint to get a random word from a specific difficulty level
@router.get("/random_word/{difficulty}")
def get_random_word(difficulty: int, db: Session = Depends(get_db)):
    if difficulty == 1:
        word = fetch_random_word(WordsSheet1, db)
    elif difficulty == 2:
        word = fetch_random_word(WordsSheet2, db)
    elif difficulty == 3:
        word = fetch_random_word(WordsSheet3, db)
    elif difficulty == 4:
        word = fetch_random_word(WordsSheet4, db)
    elif difficulty == 5:
        word = fetch_random_word(WordsSheet5, db)
    else:
        raise HTTPException(status_code=400, detail="Invalid difficulty level. Please choose between 1 and 5.")

    if word:
        return {
            "word": word.word,
            "part_of_speech": word.part_of_speech,
            "meaning": word.meaning,
            "sentence": word.sentence,
            "origin": word.origin
        }
    else:
        raise HTTPException(status_code=404, detail="No more unused words available in this sheet.")
    
    # In your FastAPI backend (words.py)

@router.get("/remaining_words/{difficulty}")
def get_remaining_words(difficulty: int, db: Session = Depends(get_db)):
    if difficulty == 1:
        remaining = db.query(WordsSheet1).filter_by(used=False).count()
    elif difficulty == 2:
        remaining = db.query(WordsSheet2).filter_by(used=False).count()
    elif difficulty == 3:
        remaining = db.query(WordsSheet3).filter_by(used=False).count()
    elif difficulty == 4:
        remaining = db.query(WordsSheet4).filter_by(used=False).count()
    elif difficulty == 5:
        remaining = db.query(WordsSheet5).filter_by(used=False).count()
    else:
        raise HTTPException(status_code=400, detail="Invalid difficulty level.")

    return {"remaining": remaining}

