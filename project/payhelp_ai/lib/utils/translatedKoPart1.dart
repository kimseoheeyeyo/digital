import 'package:payhelp_ai/utils/json_utils.dart';

final flattenedKoPart1 = flattenJson(translatedKoPart1);

const Map<String, dynamic> translatedKoPart1 = {
  "calendar_calc_page": {
    "page_title": "날짜 선택형 계산기",
    "hourly_wage": "시급",
    "hourly_wage_hint": "hourly wage",
    "minimum_wage_notice": "※ 2025년 기준 최저시급: 10,030원",
    "work_time_label": "날짜별 근무 시간 입력 (시간 단위)",
    "work_hour_hint": "근무 시간 (hours)",
    "actual_amount_received_label": "실제로 받은 금액 (선택)",
    "actual_amount_received_hint": "actual amount received (optional)",
    "calculate_button": "계산하기",
    "expected_wage": "총 예상 임금",
    "received_amount": "받은 금액",
    "difference": "차액",
    "wage_delayed_warning": "⚠️ 임금체불이 예상됩니다.",
    "wage_ok_notice": "✅ 임금체불이 없어 보입니다.",
    "below_minimum_warning": "⚠️ 최저임금 위반 가능성이 있습니다."
  },
  "chat_page": {
    "page_title": "GPT 상담",
    "hint_input_message": "메시지를 입력하세요...",
    "error_message": "⚠️ 오류가 발생했습니다: {{error}}",
    "loading_message": "로딩 중...",
    "user_role": "user",
    "assistant_role": "assistant"
  },
  "document_chat_page": {
    "page_title": "Petition Assistant",
    "loading_message": "진정서 문서를 생성 중입니다...",
    "error_message": "⚠️ 오류가 발생했습니다: {{error}}\\n서버 응답을 확인해주세요.",
    "document_complete": "진정서 작성이 완료되었습니다! \n아래의 문서 아이콘을 클릭하세요.",
    "document_incomplete": "필요한 정보가 부족하여 추가 질문이 필요합니다:\n{{questions}}",
    "document_retry_message": "필요한 정보가 부족합니다. 다시 입력해주세요.",
    "document_unknown_error": "⚠️ 알 수 없는 오류가 발생했습니다.",
    "button_open_pdf": "PDF 문서 열기",
    "button_open_hwp": "HWP 문서 열기",
    "hint_input_message": "메시지를 입력하세요...",
    "tooltip_document_list": "Petition List"
  },
  "document_guide_page": {
    "page_title_prefix": "서류 안내 - ",
    "instruction_message": "{{problem_type}} 문제로 신고하려면 다음 서류가 필요합니다.",
    "required_documents_title": "✅ 필수 서류",
    "recommended_documents_title": "📌 있으면 좋은 서류",
    "no_document_info": "해당 문제 유형에 대한 서류 정보가 없습니다.",
    "wage_calc_button": "임금체불 계산하러 가기",
    "report_step_button": "신고 절차 안내로 이동",
    "document_types": {} // 필요한 경우 문서 종류 추가 가능
  },
  "document_page": {
    "page_title": "진정서 목록",
    "loading_message": "불러오는 중...",
    "error_message_prefix": "문서 불러오기 실패: ",
    "empty_message": "아직 생성된 문서가 없습니다",
    "document_name_prefix": "진정서",
    "document_format_dialog_title": "문서 형식 선택",
    "document_format_dialog_content": "어떤 형식으로 열까요?",
    "download_pdf_button": "PDF 다운로드",
    "download_hwp_button": "HWP 다운로드",
    "created_date_prefix": "생성일: ",
    "view_full_button": "전체보기",
    "download_button": "다운로드"
  },
  "document_names": {
    "employment_contract": "근로계약서",
    "pay_statement": "급여 명세서",
    "bank_record": "통장 입출금 내역",
    "time_record": "출퇴근 기록",
    "recorded_audio": "녹취 자료",
    "dismissal_notice": "해고 통보서",
    "resignation_proof": "사직서 요청 증빙",
    "dismissal_recording": "해고 관련 녹취",
    "witness_statement": "증언 확보",
    "medical_report": "상해 진단서",
    "cctv_video": "CCTV 영상",
    "incident_summary": "관련 상황 설명서",
    "supporting_material": "증빙 가능 자료"
  },
  "how_to_report_page": {
    "page_title": "신고 방법 자세히 보기",
    "section_check_before": "💡 신고 전 확인사항",
    "check_before_1": "사업주와 먼저 임금 지급을 요청해보는 것이 좋습니다.",
    "check_before_2": "가능하다면 서면, 문자, 이메일 등으로 요청 내역을 남겨두세요.",
    "check_before_3": "부당해고나 폭언·폭행 등은 증거 자료 확보가 중요합니다.",
    "section_how_to_write": "📄 진정서 작성 방법",
    "how_to_write_1": "진정인은 본인(또는 대리인)이어야 합니다.",
    "how_to_write_2": "다음 내용을 포함해 작성하세요:",
    "how_to_write_2_1": "근무 기간과 시급, 월급 등 임금 조건",
    "how_to_write_2_2": "발생한 문제와 사업주의 대응",
    "how_to_write_2_3": "요청한 날짜 및 횟수, 결과",
    "section_how_to_submit": "🧾 접수 방법",
    "submit_1": "온라인 접수: [고용노동부 민원마당](https://www.minwon.go.kr)에서 공인인증서 또는 휴대폰 인증 후 가능",
    "submit_2": "방문 접수: 가까운 지방고용노동청 또는 지청의 진정접수처에 직접 제출",
    "section_notice": "📌 유의사항",
    "notice_1": "신고가 접수되면 사업주에게 연락이 갈 수 있습니다.",
    "notice_2": "사실 확인을 위해 추가 자료를 요구받을 수 있습니다.",
    "notice_3": "신고 후 처리까지 수일에서 수주 소요될 수 있습니다."
  },
  "monthly_calc_page": {
    "title": "월급 계산기",
    "input_hourly_wage": "시급",
    "input_hours_per_day": "하루 근무 시간",
    "input_days_per_week": "주당 근무일",
    "input_weeks": "총 근무 주 수",
    "input_actual_received": "실제로 받은 금액 (선택)",
    "button_calculate": "계산하기",
    "result_expected_wage": "총 예상 임금",
    "result_actual_received": "받은 금액",
    "result_difference": "차액",
    "alert_unpaid_wages": "⚠️ 임금체불이 예상됩니다.",
    "alert_no_unpaid": "✅ 임금체불이 없어 보입니다.",
    "alert_minimum_violation": "⚠️ 최저임금 위반 가능성이 있습니다.",
    "notice_minimum_wage": "※ 2025년 기준 최저시급: 10,030원"
  }
};