from fastapi import HTTPException, APIRouter, Depends
import uuid, bcrypt
from models.user import User
from pydantic_schemas.user_create import UserCreate
from database import get_db
from  sqlalchemy.orm import joinedload, Session

from pydantic_schemas.user_login import UserLogin
import jwt
from middleware.auth_iddleware import auth_middleware
router = APIRouter()

@router.post('/signup', status_code=201 )
def signup_user(user: UserCreate, db: Session=Depends(get_db)):
    #check if user exist in db
    
    user_db = db.query(User).filter(User.email == user.email).first()
    if  user_db:
        raise HTTPException(400,'User with same  email already exist')
    hash_pw = bcrypt.hashpw(user.password.encode('utf-8'), bcrypt.gensalt())
    #add user to db
    user_db = User(id=str(uuid.uuid4()), name=user.name, email=user.email, password=hash_pw)
    db.add(user_db)
    db.commit()
    db.refresh(user_db)
    
    return user_db

@router.post('/login')
def login_user(user: UserLogin, db: Session= Depends(get_db)):
    #check if user with same email exist or not
    user_db = db.query(User).filter(User.email == user.email).first()
    if  not user_db:
        raise HTTPException(400,'User does not exist, please signup first')
   #password matching or not
    is_match = bcrypt.checkpw(user.password.encode(), user_db.password)
    
    if not is_match:
        raise HTTPException(400,'Incorrect password!')
    token = jwt.encode({
        'id': user_db.id
    }, 
               'password_key')
    return {'token': token, 'user': user_db}

@router.get('/')
def get_user_data(db: Session= Depends(get_db), user_dict =Depends(auth_middleware)):
    #postgress database get the user
    user = db.query(User).filter(User.id == user_dict['uid']).options(
        joinedload(User.favorites)).first()
    
    if not user:
        raise HTTPException(404, 'User not found!')
    return user

    