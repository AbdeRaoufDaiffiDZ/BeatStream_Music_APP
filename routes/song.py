import uuid
from fastapi import APIRouter, Depends, File, Form, UploadFile
from database import get_db
from sqlalchemy.orm import Session, joinedload

from middleware.auth_iddleware import auth_middleware
import cloudinary
import cloudinary.uploader
from cloudinary.utils import cloudinary_url

from models.favorite import Favorite
from models.song import Song
from pydantic_schemas.favorite_song import FavoriteSong


router = APIRouter()

# Configuration       
cloudinary.config( 
    cloud_name = "dauiqpfoi", 
    api_key = "447715929225754", 
    api_secret = "Phpr6lWMxuWPM5-oLcv7Jm_b_Sw", # Click 'View API Keys' above to copy your API secret
    secure=True
)


@router.post('/upload')
def upload_song(song: UploadFile = File(...), 
                thumbnail: UploadFile= File(...),
                artist: str = Form(...),
                song_name: str = Form(...), hex_code: str = Form(...),
                
                db: Session = Depends(get_db), user_dic = Depends(auth_middleware)):
    song_id = str(uuid.uuid4())
    song_res = cloudinary.uploader.upload(song.file, folder=f'songs/{song_id}', resource_type ='auto', )
    thumbnail_res = cloudinary.uploader.upload(thumbnail.file, folder=f'songs/{song_id}', resource_type = 'image')
    song_data = Song(id = song_id, artist=artist, name= song_name, url=song_res['url'],thumbnail=thumbnail_res['url'], color=hex_code)
    db.add(song_data)
    db.commit()
    db.refresh(song_data)
    
    
    return 'ok'

@router.get('/list')
def list_songs(db: Session=Depends(get_db), auth_dic = Depends(auth_middleware)):
    songs = db.query(Song).all()
    return songs

@router.post('/favorite')
def favorite_song(
    fav_song: FavoriteSong,
    db: Session=Depends(get_db), auth_dic = Depends(auth_middleware), ):
    #song already favorite
    user_id = auth_dic['uid']
    
    favorite = db.query(Favorite).filter(Favorite.song_id == fav_song.song_id, Favorite.user_id == user_id).first()
    #if the song is favorite, unfavorite
    
    if favorite:
        db.delete(favorite)
        db.commit()
        return {'message': False}
    #if the song is not favorite, favorite
    else: 
        id = str(uuid.uuid4())
        print(id)
        new_fav = Favorite(id=id, song_id = fav_song.song_id, user_id= user_id)
        db.add(new_fav)
        db.commit()
        
        return {'message': True}
    

@router.get('/list/favorite')
def list_songs(db: Session=Depends(get_db), auth_dic = Depends(auth_middleware)):
    user_id = auth_dic['uid']
    
    favorites = db.query(Favorite).filter(Favorite.user_id == user_id).options(
        joinedload(Favorite.song)).all()
    return favorites
