import 'package:payhelp_ai/utils/json_utils.dart';

final flattenedKoPart2 = flattenJson(translatedKoPart2);

const Map<String, dynamic> translatedKoPart2 = {
  "problem_select_page": {
    "title": "어떤 문제로 신고를 원하시나요?",
    "problem_list0": "임금 상담",
    "problem_list1":   "임금 체불",
    "problem_list2":  "부당 해고",
    "problem_list3":  "폭언·폭행",
    "problem_list4":  "장시간 근무",
    "problem_list5":  "기타",
    "inquiry_prompt": "💬 아니면 상담을 원하시나요?",
    "inquiry_info": "노동자 권익 보호를 위한 기관을 소개합니다:\n\n• 고용노동부 고객상담센터 ☎️ 1350 (유료, 평일 9시~18시)\n• 서울외국인근로자센터 ☎️ 02-6908-1777\n• 경기외국인근로자지원센터 ☎️ 031-492-9341\n상담은 한국어 외에도 다국어(영어, 중국어, 베트남어 등)로 가능합니다.",
    "button_language_reset": "언어 선택으로 돌아가기"
  },
  "pdf_viewer_page": {
    "title": "전체보기"
  },
  "report_steps_page": {
    "title": "신고 절차 안내",
    "description_wage": "임금 체불 관련 신고는 다음 순서대로 진행됩니다.",
    "description_abuse": "폭언·폭행 관련 신고는 다음 순서대로 진행됩니다.",
    "description_dismiss": "부당 해고 관련 신고는 다음 순서대로 진행됩니다.",
    "description_overtime": "장시간 근무 관련 신고는 다음 순서대로 진행됩니다.",
    "description_other": "노동 관련 문제는 다음과 같은 절차를 참고할 수 있습니다.",
    "step1_wage": "1단계. 사업주에게 요구",
    "desc1_wage": "먼저 사업주에게 임금 지급을 요청해보세요.",
    "step1_abuse": "1단계. 증거 확보",
    "desc1_abuse": "녹취, 진단서, CCTV 등 가능한 증거를 확보하세요.",
    "step1_dismiss": "1단계. 해고 증빙 확보",
    "desc1_dismiss": "해고 통보서, 대화 내용 등 관련 자료를 확보하세요.",
    "step1_overtime": "1단계. 근무 기록 수집",
    "desc1_overtime": "출퇴근 시간 기록, 근로계약서 등을 모아두세요.",
    "step1_other": "1단계. 문제 정리",
    "desc1_other": "발생한 문제를 정리하고 어떤 조치가 필요한지 생각해보세요.",
    "step2": "2단계. 진정서 작성",
    "desc2": "관할 노동청에 제출할 진정서를 준비합니다.",
    "step3": "3단계. 진정 접수",
    "desc3": "온라인 또는 가까운 노동청을 방문해 접수합니다.",
    "button_how_to_report": "신고 방법 자세히 보기",
    "button_create_petition": "진정서 자동 작성하기",
    "illegal_notice_title": "⚠️ 불법체류자도 도움받을 수 있어요",
    "illegal_notice_description": "신분이 불안정하더라도 노동 관련 피해를 당하셨다면 보호받을 수 있는 방법이 있습니다. 걱정하지 마시고 도움을 요청해보세요.",
    "button_see_protection": "불법체류자 보호 정보 보기"
  },
  "support_page": {
    "title": "불법체류자 보호 정보",
    "headline": "🛡️ 신분이 불안정해도 도움을 받을 수 있습니다.",
    "description_main": "대한민국의 노동법은 체류 자격과 관계없이 모든 노동자의 권리를 보호합니다. 불법체류자 신분이더라도 임금 체불, 부당해고, 폭언·폭행 등으로부터 보호받을 수 있으며, 고용노동부에 진정서를 제출해 도움을 요청할 수 있습니다.",
    "subsection_title": "📍 보호를 받을 수 있는 기관 안내:",
    "institution_info": "• 고용노동부 고객상담센터 ☎️ 1350 (유료, 평일 9시~18시)\n• 서울외국인근로자센터 ☎️ 02-6908-1777\n   - 서울 구로구 가마산로 272, 2층\n• 경기외국인근로자지원센터 ☎️ 031-492-9341\n   - 경기도 안산시 단원구 원곡로 34, 3층",
    "anonymous_info": "💬 익명으로 신고하거나 상담받을 수도 있으며, 신분 노출에 대한 두려움을 줄이기 위한 보호 조치도 마련되어 있습니다."
  },
  "wage_calc_page": {
    "title": "임금체불 계산기",
    "select_method_prompt": "어떤 방식으로 계산할까요?",
    "calendar_mode_title": "근무한 날짜 직접 선택해서 계산하기",
    "calendar_mode_subtitle": "Select working days to calculate",
    "monthly_mode_title": "월급형 계산기 (고정 근무)",
    "monthly_mode_subtitle": "Monthly/Weekly wage (fixed hours)",
    "calendar_ex_title": "근무한 날짜 선택하여 계산하기",
    "calendar_ex_desc": "날마다 근무한 시간이 다른 경우에 추천합니다.",
    "calendar_ex_eng": "Recommended if working hours vary each day.",
    "monthly_ex_title": "주급 및 월급으로 계산하기",
    "monthly_ex_desc": "근무한 시간이 일정할 경우에 추천합니다.",
    "monthly_ex_eng": "Recommended if working hours are fixed and regular."
  },
  "wage_counseling_page": {
    "title": "임금 상담",
    "input_hint": "상담할 내용을 입력하세요...",
    "error_server": "⚠️ 서버 오류: ",
    "error_network": "⚠️ 네트워크 오류: "
  },
  "gpt_button": {
    "gpt_button": "GPT에게 질문하고 도움을 받아보세요."
  },
  "common": {
    "change_language": "언어 변경"
  }
};

