import os
from dotenv import load_dotenv

# .env 파일 로드
load_dotenv()

# 환경변수 불러오기
BASE_API_URL = os.getenv("BASE_API_URL")
GPT_API_KEY = os.getenv("GPT_API_KEY")
GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
