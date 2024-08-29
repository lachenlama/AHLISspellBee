from sqlalchemy import Column, Integer, String, Text, Boolean
from .database import Base

class WordsSheet1(Base):
    __tablename__ = "words_sheet1"

    serial_no = Column(Integer, primary_key=True, unique=True, index=True)
    word = Column(String, index=True, nullable=False)
    part_of_speech = Column(String)
    meaning = Column(Text, nullable=False)
    origin = Column(Text, nullable=False)
    sentence = Column(Text, nullable=False)
    used = Column(Boolean, default=False, nullable=False)

class WordsSheet2(Base):
    __tablename__ = "words_sheet2"

    serial_no = Column(Integer, primary_key=True, unique=True, index=True)
    word = Column(String, index=True, nullable=False)
    part_of_speech = Column(String)
    meaning = Column(Text, nullable=False)
    origin = Column(Text, nullable=False)
    sentence = Column(Text, nullable=False)
    used = Column(Boolean, default=False, nullable=False)

class WordsSheet3(Base):
    __tablename__ = "words_sheet3"

    serial_no = Column(Integer, primary_key=True, unique=True, index=True)
    word = Column(String, index=True, nullable=False)
    part_of_speech = Column(String)
    meaning = Column(Text, nullable=False)
    origin = Column(Text, nullable=False)
    sentence = Column(Text, nullable=False)
    used = Column(Boolean, default=False, nullable=False)

class WordsSheet4(Base):
    __tablename__ = "words_sheet4"

    serial_no = Column(Integer, primary_key=True, unique=True, index=True)
    word = Column(String, index=True, nullable=False)
    part_of_speech = Column(String)
    meaning = Column(Text, nullable=False)
    origin = Column(Text, nullable=False)
    sentence = Column(Text, nullable=False)
    used = Column(Boolean, default=False, nullable=False)

class WordsSheet5(Base):
    __tablename__ = "words_sheet5"

    serial_no = Column(Integer, primary_key=True, unique=True, index=True)
    word = Column(String, index=True, nullable=False)
    part_of_speech = Column(String)
    meaning = Column(Text, nullable=False)
    origin = Column(Text, nullable=False)
    sentence = Column(Text, nullable=False)
    used = Column(Boolean, default=False, nullable=False)
