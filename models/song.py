from sqlalchemy import Column, TEXT, VARCHAR, LargeBinary
from models.base import Base

class Song(Base):
    __tablename__ = 'songs'
    id = Column(TEXT, primary_key=True)
    artist = Column(VARCHAR(100))
    name = Column(VARCHAR(100))
    color = Column(VARCHAR(100))
    url = Column(VARCHAR(1000))
    thumbnail = Column(VARCHAR(1000))
    
    
