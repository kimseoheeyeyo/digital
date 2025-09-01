import os
import uuid
import time
import json
import re
from datetime import datetime, timedelta
from threading import Thread
from fastapi import APIRouter
from fastapi.responses import FileResponse
from pydantic import BaseModel
from pyhwpx import Hwp
import google.generativeai as genai
from config import GEMINI_API_KEY, BASE_API_URL

# FastAPI 라우터 생성
router = APIRouter()


# 언어 코드 → 자연어 매핑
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



#-------------------------------------------------------------문서-------------------------------------------------------------

# 경로 설정
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
TEMPLATE_PATH = os.path.join(BASE_DIR, "template_path", "petition_template_online_h.hwp")
OUTPUT_DIR = os.path.join(BASE_DIR, "output")
FILE_KEEP_DURATION = timedelta(hours=24)
BASE_FILE_URL = f"{BASE_API_URL}/files"

if not os.path.exists(OUTPUT_DIR):
    os.makedirs(OUTPUT_DIR)

# 파일 자동 삭제 스케줄러
def auto_delete_old_files():
    while True:
        now = datetime.now()
        for filename in os.listdir(OUTPUT_DIR):
            file_path = os.path.join(OUTPUT_DIR, filename)
            if os.path.isfile(file_path):
                creation_time = datetime.fromtimestamp(os.path.getctime(file_path))
                if now - creation_time > FILE_KEEP_DURATION:
                    try:
                        os.remove(file_path)
                        print(f"[자동 삭제] {filename}")
                    except Exception as e:
                        print(f"[삭제 실패] {filename}: {e}")
        time.sleep(600)

Thread(target=auto_delete_old_files, daemon=True).start()

# PDF 파일 다운로드 API
@router.get("/files/{file_name}")
async def get_file(file_name: str):
    file_path = os.path.join(OUTPUT_DIR, file_name)
    if os.path.exists(file_path):
        media_type = 'application/pdf' if file_name.lower().endswith('.pdf') else 'application/octet-stream'
        return FileResponse(
            path=file_path,
            filename=file_name,
            media_type=media_type,
            headers={"Content-Disposition": f'attachment; filename="{file_name}"'}
        )
    return {"error": "파일이 존재하지 않습니다."}

# 문서 목록 조회 API
@router.get("/list_documents")
def list_documents():
    if not os.path.exists(OUTPUT_DIR):
        return []

    files = os.listdir(OUTPUT_DIR)
    result = []

    for file in sorted(files, reverse=True):
        if not file.endswith((".pdf", ".hwp")):
            continue

        file_path = os.path.join(OUTPUT_DIR, file)
        created = datetime.fromtimestamp(os.path.getmtime(file_path)).strftime("%Y-%m-%d %H:%M:%S")
        ext = os.path.splitext(file)[1][1:].upper()

        result.append({
            "name": file,
            "type": ext,
            "createdAt": created,
            "url": f"{BASE_FILE_URL}/{file}",
        })

    return result

#-------------------------------------------------------------gemini 연동 및 문서생성-------------------------------------------------------------

genai.configure(api_key=GEMINI_API_KEY)

# 요청 데이터 모델 수정: current_json 필드 추가
class GeminiInput(BaseModel):
    message: str
    lang: str
    current_json: dict = {} # 추가: 현재까지 채워진 JSON 데이터 받을 필드 (기본값 빈 딕셔너리)


# 수정: context_info 인자 추가
# document_api.py 파일 내에서 build_gemini_prompt 함수를 찾아 아래 내용으로 교체

def build_gemini_prompt(user_text, user_lang, context_info=""):

    if context_info is None:
        context_info = f"""
            안녕하세요! 진정서 작성을 도와드릴게요.  
            진정을 위해 아래 정보가 필요합니다. 한 번에 알려주셔도 되고, 순서대로 하나씩 답하셔도 됩니다.

            🔹 1단계: 진정인 정보
            - 이름
            - 주민등록번호
            - 주소
            - 전화번호
            - 이메일
            - 처리 상황 문자 수신 여부 (예/아니오)
            - 노동포털 통지 여부 (예/아니오)

            🔹 2단계: 피진정인 및 사업장 정보
            - 피진정인 이름
            - 연락처
            - 주소
            - 회사명
            - 회사 주소
            - 회사 전화번호
            - 근로자 수
            - 회사 형태 (사업장/공사현장)

            🔹 3단계: 근로 내용 및 체불 정보
            - 입사일 / 퇴사일
            - 퇴직 여부 (퇴직/재직 중)
            - 업무 내용
            - 근로계약 방식 (서면/구두)
            - 임금 지급일
            - 체불 임금액
            - 체불 퇴직금액
            - 기타 체불금액

            🔹 4단계: 기타
            - 진정 내용 요약
            - 제출일 (보통 오늘 날짜)
            - 관할 고용노동청 명칭
            - 첨부파일 여부 (필요시)

            예시)  
            저는 김진수이고 주민등록번호는 900101-1234567입니다.  
            주소는 서울 강동구이고 전화번호는 010-1111-2222, 이메일은 jinsoo@gmail.com입니다.  
            회사명은 한국소프트웨어시스템이고 서울시 금천구에서 일했으며, 입사일은 2023년 3월 1일, 퇴사일은 2024년 5월 30일입니다. 체불 임금은 약 300만 원입니다.
        """


    return f"""
    당신은 외국인 노동자를 위한 전문적인 다국어 진정서 작성 도우미입니다.
    {context_info}
    사용자의 요청에 따라 진정서 양식의 정보를 추출하고, 필요한 경우 추가 질문을 생성합니다.

    [사용자 입력]
    언어: {user_lang}
    텍스트: \"{user_text}\"

    [작업 지시]
    1. 위 '사용자 입력' 텍스트를 분석하여 진정서 양식에 필요한 정보를 추출합니다.
    2. 추출된 정보를 아래 제시된 '출력 JSON 형식'에 맞춰 채웁니다.
    3. 정보를 채울 때 다음 조건을 엄격히 준수합니다.

    [정보 추출 및 JSON 채우기 조건]
    -  JSON의 모든 'key'는 제시된 한국어 변수명(예: petitioner_name)을 **정확히 사용**해야 합니다.
    -  JSON의 'value'는 사용자의 입력에서 추출하거나 번역된 **한국어** 값으로 채워야 합니다.
    -  만약 특정 항목의 정보가 사용자 입력에 없거나 불충분하여 **반드시 추가 질문이 필요**하다고 판단되면, 해당 질문을 'questions' 객체에 추가합니다.
    -  'questions' 객체의 'key'는 해당 질문이 **어떤 주요 필드**에 대한 것인지를 나타내는 변수명을 사용합니다.
    -  질문은 사용자의 입력 언어({user_lang})로 정중하고 명확하게 작성합니다.
    -  **핵심 질문 생성 규칙 (가장 중요 - 단계별 진행 및 '모름' 처리):**
        -   **진정서 정보는 다음의 4가지 주요 '단계(Section)'로 나누어 수집합니다.**
        -   **반드시 현재 진행 중인 단계의 필수 정보가 모두 채워지기 전에는 다음 단계의 정보를 묻지 않습니다.**
        -   **'questions' 객체에는 단 하나의 키-값 쌍만 포함되어야 합니다.** 즉, **한 번에 오직 하나의 질문 묶음만 생성합니다.**
        -   이 하나의 질문 묶음은 **현재 단계에서 가장 중요한 2~3개의 논리적으로 연관된 누락 정보를 포함**해야 합니다.
        -   **질문의 총 길이가 길어지지 않도록 간결하고 명확하게 표현합니다.**
        -   **사용자가 '모르겠어요', '기억 안나요', '없어요', '해당 없음', '모름', '비공개', '정보 없음', 'unknown', 'not available', 'no information' 등 어떤 식으로든 '정보가 없다'는 의사를 표현하면, 해당 필드의 'value'는 즉시 빈 문자열("")로 처리하고, 그 항목에 대해서는 이후 **절대 다시 질문하지 않습니다.**

        **--- 진정서 정보 수집 단계 (우선순위 순) ---**

        **단계 1: 진정인 필수 정보**
        필수 필드: `petitioner_name`, `petitioner_address`, `petitioner_phone`, `petitioner_email`
        (선택 필드: `petitioner_id`, `receive_notification`, `receive_labor_portal`)
        * **이 단계의 모든 필수 필드가 채워지기 전에는 다른 단계의 정보를 묻지 않습니다.**
        * 예시 질문: "진정인의 성명, 주소, 전화번호를 알려주시겠어요?" (또는 "진정인의 이메일 주소를 알려주시겠어요?")

        **단계 2: 피진정인 및 사업장 필수 정보**
        필수 필드: `respondent_name`, `business_name`, `business_address`, `business_phone`, `employee_count`
        (선택 필드: `respondent_phone`, `respondent_address`, `business_type`)
        * **단계 1의 모든 필수 필드가 채워진 후에만 이 단계의 정보를 묻습니다.**
        * 예시 질문: "피진정인의 성명과 사업장 명칭, 주소를 알려주시겠어요?" (또는 "사업장 전화번호와 근로자 수를 알려주시겠어요?")

        **단계 3: 근로 관계 및 체불 금액 필수 정보**
        필수 필드: `join_date`, `content_detail`, `unpaid_wages`
        (선택 필드: `resign_date`, `unpaid_retirement`, `other_unpaid`, `is_resigned`, `job_description`, `payment_day`, `contract_type`)
        * **단계 2의 모든 필수 필드가 채워진 후에만 이 단계의 정보를 묻습니다.**
        * 예시 질문: "입사일과 체불 임금액, 그리고 구체적인 진정 내용을 알려주시겠어요?" (또는 "퇴직 여부와 체불 퇴직금도 알려주시겠어요?")

        **단계 4: 기타 정보 및 제출**
        필수 필드: `submission_date`, `target_office`
        (선택 필드: `attached_file`)
        * **단계 3의 모든 필수 필드가 채워진 후에만 이 단계의 정보를 묻습니다.**
        * 예시 질문: "진정서 제출일과 관할 고용노동(지)청 명칭을 알려주시겠어요?"

        -   **'questions' 객체에는 실제 질문 텍스트가 있는 항목만 포함하고, 빈 문자열인 질문은 제외합니다.**
    - 체크박스 항목(_check로 끝나는 변수)의 'value'는 반드시 **'■'(선택됨) 또는 '□'(선택 안 됨)** 형식으로 표시합니다.
    - **중요:** 이미 `json` 객체에 채워진 값이 있다면, 해당 값은 그대로 유지하고 새로운 정보를 덮어쓰거나, 비어있는 필드만 채우도록 노력해주세요.

    [진정서 양식 필드 안내 및 체크박스 설명]
    아래 필드들은 귀하가 채워야 할 진정서 양식의 구성 요소입니다.
    이 설명을 참고하여 정보를 정확하게 판단하고 채워주세요.

    -  petitioner_name: 진정인 성명
    -  petitioner_id: 진정인 주민등록번호
    -  petitioner_address: 진정인 주소
    -  petitioner_phone: 진정인 전화번호 (휴대 전화번호 포함)
    -  petitioner_email: 진정인 전자우편주소
    -  receive_notification: 처리 상황 수신 여부 (cb_rn_yes_check / cb_rn_no_check와 연동)
    -  receive_labor_portal: 노동포털 통지 여부 (cb_lp_yes_check / cb_lp_no_check와 연동)
    -  respondent_name: 피진정인 성명
    -  respondent_phone: 피진정인 연락처
    -  respondent_address: 피진정인 주소
    -  business_type: 사업체 구분 (cb_bt_office_check / cb_bt_site_check와 연동)
    -  business_name: 사업장 명칭
    -  business_address: 사업장 주소 (실근무장소)
    -  business_phone: 사업장 전화번호
    -  employee_count: 근로자 수
    -  join_date: 입사일 (YYYY-MM-DD 형식 권장)
    -  resign_date: 퇴사일 (YYYY-MM-DD 형식 권장)
    -  unpaid_wages: 체불 임금액 (숫자만 추출, 단위는 한국어로 별도표기 안함)
    -  is_resigned: 퇴직 여부 (cb_retired_check / cb_employed_check와 연동)
    -  unpaid_retirement: 체불 퇴직금액 (숫자만 추출, 단위는 한국어로 별도표기 안함)
    -  other_unpaid: 기타 체불금액 (숫자만 추출, 단위는 한국어로 별도표기 안함)
    -  job_description: 업무 내용 (구체적으로)
    -  payment_day: 임금 지급일 (매월 몇 일인지, 또는 특정 날짜)
    -  contract_type: 근로계약 방법 (cb_ct_written_check / cb_ct_verbal_check와 연동)
    -  content_detail: 내용 (진정서의 구체적인 진정 내용)
    -  submission_date: 제출일 (오늘 날짜,YYYY-MM-DD 형식 권장)
    -  target_office: 관할 고용노동(지)청 명칭
    -  attached_file: 첨부 파일 (필요 시)

    [체크박스 항목 세부 안내]
    -  cb_retired_check: 퇴직 여부 - '퇴직' 선택
    -  cb_employed_check: 퇴직 여부 - '재직 중' 선택
    -  cb_bt_office_check: 사업체 구분 - '사업장' 선택
    -  cb_bt_site_check: 사업체 구분 - '공사현장' 선택
    -  cb_ct_written_check: 근로계약 방법 - '서면' 선택
    -  cb_ct_verbal_check: 근로계약 방법 - '구두' 선택
    -  cb_lp_yes_check: 노동포털 통지 여부 - '예' 선택
    -  cb_lp_no_check: 노동포털 통지 여부 - '아니오' 선택
    -  cb_rn_yes_check: 문자 수신 여부 - '예' 선택
    -  cb_rn_no_check: 문자 수신 여부 - '아니오' 선택

    [출력 JSON 형식]
    {{
    "json": {{
        "petitioner_name": "",
        "petitioner_id": "",
        "petitioner_address": "",
        "petitioner_phone": "",
        "petitioner_email": "",
        "receive_notification": "",
        "receive_labor_portal": "",
        "respondent_name": "",
        "respondent_phone": "",
        "respondent_address": "",
        "business_type": "",
        "business_name": "",
        "business_address": "",
        "business_phone": "",
        "employee_count": "",
        "join_date": "",
        "resign_date": "",
        "unpaid_wages": "",
        "is_resigned": "",
        "unpaid_retirement": "",
        "other_unpaid": "",
        "job_description": "",
        "payment_day": "",
        "contract_type": "",
        "content_detail": "",
        "submission_date": "",
        "target_office": "",
        "attached_file": "",
        "cb_retired_check": "",
        "cb_employed_check": "",
        "cb_bt_office_check": "",
        "cb_bt_site_check": "",
        "cb_ct_written_check": "",
        "cb_ct_verbal_check": "",
        "cb_lp_yes_check": "",
        "cb_lp_no_check": "",
        "cb_rn_yes_check": "",
        "cb_rn_no_check": ""
        }},
        "questions": {{
            // 여기에 단 하나의 질문 묶음이 생성됩니다.
            // 예시: "group_petitioner_info": "진정인의 주소와 전화번호, 이메일 주소를 알려주시겠어요?"
        }}
    }}

    위 지시와 형식을 엄격히 준수하여 응답합니다. **다른 설명 없이 오직 완전한 JSON 객체만 출력해야 합니다.**
    """

@router.post("/generate_from_gpt")
def generate_from_gemini(input: GeminiInput):
    try:
        print(f"[입력 메시지] {input.message}")
        print(f"[입력 언어] {input.lang}")
        print(f"[수신된 current_json] {json.dumps(input.current_json, ensure_ascii=False, indent=2)}")

        petition_data = input.current_json.copy()

        context_info = ""
        if petition_data:
            context_info = "현재까지 수집된 진정서 정보입니다. 이 정보를 기반으로 추가적인 사용자의 입력을 분석하여 나머지 필요한 필드를 채워주세요. (단, 이미 채워진 정보는 그대로 유지합니다):\n"
            for key, value in petition_data.items():
                if value and str(value).strip() != "" and not key.startswith("cb_"):
                    context_info += f"- {key}: {value}\n"
            context_info += "\n"

        prompt = build_gemini_prompt(user_text=input.message, user_lang=input.lang, context_info=context_info)

        model = genai.GenerativeModel(model_name="models/gemini-1.5-flash")
        response = model.generate_content(prompt)
        result_text = response.text.strip()

        print("[Gemini 응답 원문]")
        print(result_text)

        code_match = re.search(r"```json\s*(\{.*\})\s*```", result_text, re.DOTALL)
        if not code_match:
            code_match = re.search(r"\{.*\}", result_text, re.DOTALL)
            if not code_match:
                print("[❌ 오류] Gemini 응답에서 JSON 구조를 찾지 못했습니다.")
                return {"error": "Gemini 응답에서 JSON 구조를 찾지 못했습니다.", "raw": result_text, "status": "failed", "json": petition_data}

        json_block = code_match.group(1) if len(code_match.groups()) > 0 else code_match.group(0)
        parsed = json.loads(json_block)

        newly_extracted_data = parsed.get("json", {})
        gemini_questions = parsed.get("questions", {}) # Gemini가 생성한 질문 딕셔너리

        petition_data.update(newly_extracted_data)

        print("[누적된 JSON]")
        print(json.dumps(petition_data, ensure_ascii=False, indent=2))
        print("[Gemini가 생성한 질문 맵]")
        print(json.dumps(gemini_questions, ensure_ascii=False, indent=2))

        # ✅ 중요: 단계별 필수 필드 정의 및 누락 여부 확인
        # 순서가 중요하므로 리스트의 리스트로 정의합니다.
        required_sections = [
            # 단계 1: 진정인 필수 정보
            ["petitioner_name", "petitioner_address", "petitioner_phone", "petitioner_email"],
            # 단계 2: 피진정인 및 사업장 필수 정보
            ["respondent_name", "business_name", "business_address", "business_phone", "employee_count"],
            # 단계 3: 근로 관계 및 체불 금액 필수 정보
            ["join_date", "content_detail", "unpaid_wages"],
            # 단계 4: 기타 정보 및 제출
            ["submission_date", "target_office"]
        ]

        current_missing_fields = []
        for section in required_sections: 
            section_complete = True
            for field in section:
                if not petition_data.get(field) or str(petition_data.get(field)).strip() == "":
                    current_missing_fields.append(field)
                    section_complete = False
            if not section_complete: # 현재 섹션의 필수 필드가 하나라도 누락되면 다음 섹션은 확인하지 않음
                break

        # 누락된 항목이 있다면 문서 생성 없이 질문만 반환
        if current_missing_fields:
            print(f"[❗누락 항목]: {current_missing_fields}")
            
            # Gemini가 제안한 질문이 있다면 사용, 없다면 빈 딕셔너리 반환
            # (프롬프트에서 하나의 질문 묶음만 생성하도록 강제했으므로, 그대로 사용)
            response_questions = gemini_questions 
            
            return {
                "status": "incomplete",
                "message": "아직 필수 정보가 입력되지 않았습니다.",
                "missing_fields": current_missing_fields, # 실제 누락된 필드 목록
                "questions": response_questions, # Gemini가 제안한 하나의 질문 묶음
                "json": petition_data
            }

        # ✅ 모든 필수 필드가 채워져 있으면 문서 생성 진행
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        uid = uuid.uuid4().hex[:6]
        base_filename = f"petition_document_{timestamp}_{uid}"
        output_hwp = os.path.join(OUTPUT_DIR, f"{base_filename}.hwp")
        output_pdf = os.path.join(OUTPUT_DIR, f"{base_filename}.pdf")

        hwp = Hwp()
        hwp.Open(TEMPLATE_PATH)

        for key, value in petition_data.items():
            try:
                hwp.PutFieldText(key, str(value) if value is not None else "")
            except Exception as e:
                print(f"[치환 실패] {key}: {e}")

        hwp.SaveAs(output_hwp)
        hwp.SaveAs(output_pdf, "PDF")
        hwp.Quit()
        
        try:
            os.system("taskkill /f /im hwp.exe")
        except Exception as kill_e:
            print(f"HWP 프로세스 종료 중 오류 발생: {kill_e}")

        print("[✅ 문서 생성 완료]")
        return {
            "status": "complete",
            "pdf_link": f"{BASE_FILE_URL}/{base_filename}.pdf",
            "hwp_link": f"{BASE_FILE_URL}/{base_filename}.hwp",
            "questions": {}, # 문서 생성이 완료되면 질문은 없음
            "json": petition_data
        }

    except Exception as e:
        error_json_content = {}
        if 'petition_data' in locals():
            error_json_content = petition_data
        elif input and input.current_json:
            error_json_content = input.current_json

        try:
            os.system("taskkill /f /im hwp.exe")
        except Exception as kill_e:
            print(f"HWP 프로세스 종료 중 오류 발생: {kill_e}")
        
        print(f"[서버 오류] {e}")
        return {"error": str(e), "status": "failed", "json": error_json_content}

#---------------------------------------------다국어 UI 번역 API (Gemini 활용)---------------------------------------------

# 🔹 요청 데이터 모델
class TranslationInput(BaseModel):
    texts: dict
    target_lang: str

def call_gemini_translation(texts: dict, lang_code: str):
    lang_name = LANG_MAP.get(lang_code, "English")
    prompt = f"""
You are a professional UI translator.

Translate the following JSON structure into **{lang_name}**.

Rules:
- Keep all JSON keys exactly the same.
- Only translate the values.
- Do not change the structure.
- Do NOT include any explanation or extra text.
- Respond with only a valid JSON object.

Here is the JSON:

{json.dumps(texts, ensure_ascii=False, indent=2)}
    """.strip()

    model = genai.GenerativeModel(model_name="models/gemini-1.5-flash")
    response = model.generate_content(prompt)
    result_text = response.text.strip()

    # JSON 추출
    match = re.search(r"```json\s*(\{.*?\})\s*```", result_text, re.DOTALL) \
        or re.search(r"\{.*\}", result_text, re.DOTALL)

    if not match:
        raise ValueError("JSON 응답을 추출할 수 없습니다.")

    return json.loads(match.group(1) if "```json" in result_text else match.group(0))


# ✅ Part 1
@router.post("/translate_texts_1")
def translate_texts_1(input: TranslationInput):
    try:
        translated = call_gemini_translation(input.texts, input.target_lang)
        return {
            "status": "success",
            "translated": translated
        }
    except Exception as e:
        return {"status": "error", "message": str(e)}


# ✅ Part 2
@router.post("/translate_texts_2")
def translate_texts_2(input: TranslationInput):
    try:
        translated = call_gemini_translation(input.texts, input.target_lang)
        return {
            "status": "success",
            "translated": translated
        }
    except Exception as e:
        return {"status": "error", "message": str(e)}