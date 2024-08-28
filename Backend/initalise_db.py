from app.database import Base, engine
from app.models import WordsSheet1, WordsSheet2, WordsSheet3, WordsSheet4, WordsSheet5

# Create tables in the database if they don't already exist
Base.metadata.create_all(bind=engine)

print("Database tables created successfully.")
