from pydantic import BaseModel

class WordBase(BaseModel):
    word: str
    meaning: str
    origin: str
    sentence: str
    used: bool = False
    difficulty: int

class WordCreate(WordBase):
    pass

class Word(WordBase):
    id: int

    class Config:
        orm_mode = True
