import random
from sqlalchemy.orm import Session
from . import models, schemas

def create_word(db: Session, word: schemas.WordCreate):
    db_word = models.Word(**word.dict())
    db.add(db_word)
    db.commit()
    db.refresh(db_word)
    return db_word

def get_word(db: Session, word_id: int):
    return db.query(models.Word).filter(models.Word.id == word_id).first()

def get_unused_words(db: Session):
    return db.query(models.Word).filter(models.Word.used == False).all()

def mark_word_as_used(db: Session, word_id: int):
    db_word = db.query(models.Word).filter(models.Word.id == word_id).first()
    if db_word:
        db_word.used = True
        db.commit()
        db.refresh(db_word)
    return db_word

def get_random_word_by_difficulty(db: Session, difficulty: int):
    words = db.query(models.Word).filter(models.Word.difficulty == difficulty, models.Word.used == False).all()
    if words:
        return random.choice(words)
    return None
