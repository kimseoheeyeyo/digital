from fastapi import FastAPI
from gemini_api import router as gemini_router
from gpt_api import router as gpt_router  # ✅ 추가된 GPT API 라우터

app = FastAPI()

# 라우터 등록
app.include_router(gemini_router)
app.include_router(gpt_router)  # ✅ GPT 라우터 연결

@app.get("/")
def read_root():
    return {"message": "PayHelp API 서버가 정상 작동 중입니다!"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
