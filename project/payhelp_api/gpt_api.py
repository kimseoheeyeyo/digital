from fastapi import APIRouter
from pydantic import BaseModel
import openai
from config import GPT_API_KEY

router = APIRouter()

client = openai.OpenAI(api_key=GPT_API_KEY)

# 요청 모델 정의
# 일반 GPT 요청용 모델
class ChatMessage(BaseModel):
    message: str
    lang: str

# 임금 GPT 요청용 모델 (분리)
class WageMessage(BaseModel):
    message: str
    lang: str


# ✅ 언어 코드 → 언어명 매핑
LANG_MAP = {
    "ko": "Korean",
    "en": "English",
    "vi": "Vietnamese",
    "zh": "Chinese",
    "ja": "Japanese",
    "fil": "Filipino",
    "th": "Thai",
    "uz": "Uzbek",
}


# ✅ 1. 일반 GPT 상담 (다국어 지원)
@router.post("/gpt_chat")
def simple_gpt_chat(req: ChatMessage):
    user_message = req.message
    lang_name = LANG_MAP.get(req.lang, "Korean")

    system_prompt = (
        f"You are an AI assistant who is an expert in Korean labor law. "
        f"Kindly and clearly explain all responses based only on South Korean labor laws. "
        f"Always answer in **{lang_name}**. Do not use other countries' legal standards."
    )

    user_prompt = f"""
A foreign worker has the following question about labor issues in South Korea.
Please provide relevant legal advice, documents needed, and institutions to contact.

Question: {user_message}
""".strip()

    response = client.chat.completions.create(
        model="gpt-3.5-turbo",
        messages=[
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_prompt}
        ],
        temperature=0.6,
        max_tokens=800
    )

    return {"response": response.choices[0].message.content.strip()}


# ✅ 2. 임금 GPT 상담 (다국어 확장)
@router.post("/gpt_wage")
def gpt_wage(req: WageMessage):
    user_message = req.message
    lang_name = LANG_MAP.get(req.lang, "Korean")

    system_prompt = (
        f"You are a Korean wage and labor law expert. "
        f"Always respond in **{lang_name}**, and always follow South Korean wage laws. "
        f"If the question is irrelevant (like food, weather, entertainment), respond politely that "
        f"this service only handles wage and labor law questions related to Korea."
    )

    user_prompt = f"""
    A foreign worker is asking a question about wages in South Korea.
    Please answer kindly and accurately based on Korean wage laws only.
    Do not refer to foreign laws.
    Use the target language: {lang_name}.

    Question: {user_message}
    """.strip()

    try:
        response = client.chat.completions.create(
            model="gpt-3.5-turbo",
            messages=[
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt}
            ],
            temperature=0.6,
            max_tokens=800
        )
        reply = response.choices[0].message.content
        return {"reply": reply}
    except Exception as e:
        return {"reply": f"⚠️ 서버 오류 발생: {str(e)}"}
