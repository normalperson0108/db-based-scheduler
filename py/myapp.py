import streamlit as st
from sqlalchemy import text
import pandas as pd

# 1. 페이지 설정
st.set_page_config(layout="wide", page_title="Digital Forensic Analyst")

# 2. DB 연결 (secrets.toml 자동 로드)
conn = st.connection('mysql', type='sql')

# 3. 세션 상태 초기화 (로그인 유지용)
if "login_state" not in st.session_state:
    st.session_state["login_state"] = False
if "current_user_name" not in st.session_state:
    st.session_state["current_user_name"] = None
if "current_analyst_id" not in st.session_state:
    st.session_state["current_analyst_id"] = None

# ==========================================
# [사이드바] 로그인 기능
# ==========================================
st.sidebar.title("👤 Analyst 로그인")

if not st.session_state["login_state"]:
    # DB에서 Analyst 목록 가져오기 (드랍다운)
    try:
        analysts_df = conn.query("SELECT analyst_id, name FROM analyst", ttl=0)
        # 선택 박스: 이름 목록 표시
        selected_name = st.sidebar.selectbox("사용자 선택", analysts_df["name"])
    except:
        st.sidebar.error("DB 연결 실패 혹은 analyst 테이블이 없습니다.")
        selected_name = None

    if st.sidebar.button("로그인"):
        if selected_name:
            # 선택된 이름에 맞는 ID 찾기
            user_row = analysts_df[analysts_df["name"] == selected_name].iloc[0]
            
            st.session_state["login_state"] = True
            st.session_state["current_user_name"] = user_row["name"]
            st.session_state["current_analyst_id"] = int(user_row["analyst_id"])
            st.rerun() # 화면 새로고침
else:
    # 로그인 된 상태
    st.sidebar.success(f"접속중: {st.session_state['current_user_name']}")
    if st.sidebar.button("로그아웃"):
        st.session_state["login_state"] = False
        st.session_state["current_user_name"] = None
        st.session_state["current_analyst_id"] = None
        st.rerun()

# 로그인이 안 되어 있으면 여기서 코드 중단
if not st.session_state["login_state"]:
    st.title("로그인이 필요합니다.")
    st.stop()


# ==========================================
# [메인] 기능 선택 (탭 방식)
# ==========================================
st.title("📂 Digital Evidence Analysis System")

tab1, tab2 = st.tabs(["데이터 조회 및 분석", "태그 마스터 관리"])

# --------------------------------------------------------------------------------
# 기능 1: 테이블 조회 및 상세 분석
# --------------------------------------------------------------------------------
with tab1:
    st.subheader("1. 테이블 조회")
    
    col_input1, col_input2 = st.columns(2)
    
    with col_input1:
        # 테이블 선택 (하드코딩)
        table_list = [
            "evidence", "case_info", "analyst", 
            "evidence_tag", "evidence_comment", "tag_master",
            "safari_history", "apple_health_steps"
        ]
        selected_table = st.selectbox("조회할 테이블 선택", table_list)
        
    with col_input2:
        # 표시 개수 선택
        limit_count = st.selectbox("표시할 데이터 개수", [10, 50, 100, 300])

    # 데이터 가져오기
    try:
        query = f"SELECT * FROM {selected_table} LIMIT {limit_count}"
        df = conn.query(query, ttl=0)
        
        # Streamlit Dataframe 활용
        st.dataframe(df, use_container_width=True)
    except Exception as e:
        st.error(f"테이블 조회 오류: {e}")
        st.stop()
    
    st.divider()
    
    # 레코드 선택 및 상세 분석
    st.subheader("2. 상세 분석 및 데이터 추가")
    
    if df.empty:
        st.warning("데이터가 없습니다.")
    else:
        # 레코드 번호 선택 (-/+)
        selected_index = st.number_input(
            "레코드 번호 선택 (행 인덱스)", 
            min_value=0, 
            max_value=len(df)-1, 
            step=1,
            help="+/- 버튼을 눌러 다음 행으로 이동하세요."
        )
        
        # 선택된 행(Row) 데이터 추출
        row = df.iloc[selected_index]
        
        # [테이블 조회 기능 2] evidence_id별 태그/코멘트 개수 확인 (evidence_id가 있는 경우만)
        if "evidence_id" in df.columns:
            evidence_id = str(row["evidence_id"])
            
            # 카운트 쿼리
            try:
                count_tag = conn.query(f"SELECT COUNT(*) as cnt FROM evidence_tag WHERE evidence_id='{evidence_id}'", ttl=0).iloc[0]['cnt']
                count_cmt = conn.query(f"SELECT COUNT(*) as cnt FROM evidence_comment WHERE evidence_id='{evidence_id}'", ttl=0).iloc[0]['cnt']
                
                # 메트릭으로 표시
                m1, m2, m3 = st.columns(3)
                m1.metric("선택된 Evidence ID", evidence_id)
                m2.metric("연결된 태그 수", f"{count_tag}개")
                m3.metric("작성된 코멘트 수", f"{count_cmt}개")
            except:
                st.warning("태그/코멘트 카운트 조회 중 오류 발생 (테이블이 비어있거나 없을 수 있음)")

        else:
            st.info("evidence_id 컬럼이 없는 테이블입니다. (태그/코멘트 기능 비활성화)")

        # 레코드 내용 확인 (JSON 형태)
        with st.expander("📝 선택된 레코드 전체 내용 보기", expanded=True):
            st.json(row.to_dict())

        # -------------------------------------------------------
        # 태그 및 코멘트 기능 (evidence_id가 존재할 때만 활성화)
        # -------------------------------------------------------
        if "evidence_id" in df.columns:
            evidence_id = str(row["evidence_id"])
            current_analyst = st.session_state["current_analyst_id"]

            col_tag, col_cmt = st.columns(2)

            # [왼쪽] 태그 추가/삭제 기능
            with col_tag:
                st.write("#### 🏷️ 태그 관리")
                
                # 1. 현재 연결된 태그 조회
                my_tags = conn.query(f"""
                    SELECT et.tag_id, tm.tag_name 
                    FROM evidence_tag et
                    JOIN tag_master tm ON et.tag_id = tm.tag_id
                    WHERE et.evidence_id = '{evidence_id}'
                """, ttl=0)

                if not my_tags.empty:
                    st.write("현재 태그:")
                    for idx, tag_row in my_tags.iterrows():
                        c1, c2 = st.columns([3, 1])
                        c1.info(f"#{tag_row['tag_name']}")
                        # 태그 삭제 기능
                        if c2.button("삭제", key=f"del_tag_{idx}"):
                            with conn.session as session:
                                session.execute(
                                    text("DELETE FROM evidence_tag WHERE evidence_id=:e AND tag_id=:t"),
                                    {"e": evidence_id, "t": int(tag_row['tag_id'])}
                                )
                                session.commit()
                            st.rerun()
                else:
                    st.write("연결된 태그가 없습니다.")

                st.write("---")
                
                # 2. 태그 추가 기능
                # tag_master에서 드랍다운 가져오기
                all_tags = conn.query("SELECT * FROM tag_master", ttl=0)
                if not all_tags.empty:
                    selected_tag_name = st.selectbox("추가할 태그 선택", all_tags["tag_name"], key="tag_select")
                    
                    if st.button("태그 추가"):
                        # 선택한 태그의 ID 찾기
                        tag_id_to_add = int(all_tags[all_tags["tag_name"] == selected_tag_name]["tag_id"].iloc[0])
                        
                        # [선택] 태그가 이미 1개 연결되어 있을 경우 경고 메시지
                        current_count = conn.query(f"SELECT COUNT(*) as cnt FROM evidence_tag WHERE evidence_id='{evidence_id}'", ttl=0).iloc[0]['cnt']
                        
                        if current_count >= 1:
                            st.warning("⚠️ 이미 태그가 1개 연결되어 있습니다! (추가하려면 기존 태그 삭제 필요)")
                        else:
                            # DB 업데이트
                            try:
                                with conn.session as session:
                                    session.execute(
                                        text("INSERT INTO evidence_tag (evidence_id, tag_id, created_by, created_at) VALUES (:e, :t, :a, NOW())"),
                                        {"e": evidence_id, "t": tag_id_to_add, "a": current_analyst}
                                    )
                                    session.commit()
                                st.success("태그가 추가되었습니다.")
                                st.rerun()
                            except Exception as e:
                                st.error(f"오류 발생: {e}")
                else:
                    st.warning("등록된 태그 마스터가 없습니다.")

            # [오른쪽] 코멘트 추가/수정/삭제 기능
            with col_cmt:
                st.write("#### 💬 코멘트 관리")
                
                # 코멘트 목록 조회
                comments = conn.query(f"""
                    SELECT * FROM evidence_comment WHERE evidence_id = '{evidence_id}'
                """, ttl=0)

                # 코멘트 보여주기 & 수정/삭제
                for idx, cmt_row in comments.iterrows():
                    cid = cmt_row['comment_id']
                    
                    # ✅ FIX: 컬럼명을 comment_content로 수정
                    # (만약 에러가 계속 나면 DB의 실제 컬럼명을 확인해야 함: comment_content 혹은 content)
                    if 'comment_content' in cmt_row:
                        current_text = cmt_row['comment_content']
                    elif 'comment_con' in cmt_row: # 혹시라도 이전 이름일 경우 방어 코드
                        current_text = cmt_row['comment_con']
                    else:
                        current_text = "내용 없음"

                    with st.expander(f"코멘트 #{cid} (작성자 ID: {cmt_row['created_by']})"):
                        # 수정 기능
                        new_text = st.text_input("내용 수정", value=current_text, key=f"txt_{cid}")
                        
                        btn_col1, btn_col2 = st.columns(2)
                        if btn_col1.button("수정", key=f"upt_{cid}"):
                            with conn.session as session:
                                session.execute(
                                    # ✅ FIX: UPDATE 쿼리 컬럼명 수정
                                    text("UPDATE evidence_comment SET comment_content=:c WHERE comment_id=:i"),
                                    {"c": new_text, "i": cid}
                                )
                                session.commit()
                            st.rerun()
                            
                        # 삭제 기능
                        if btn_col2.button("삭제", key=f"del_{cid}"):
                            with conn.session as session:
                                session.execute(
                                    text("DELETE FROM evidence_comment WHERE comment_id=:i"),
                                    {"i": cid}
                                )
                                session.commit()
                            st.rerun()

                st.write("---")
                # 코멘트 추가 기능
                add_comment_text = st.text_area("새로운 코멘트 입력")
                if st.button("코멘트 등록"):
                    if add_comment_text:
                        with conn.session as session:
                            session.execute(
                                # ✅ FIX: INSERT 쿼리 컬럼명 수정
                                text("INSERT INTO evidence_comment (evidence_id, created_by, comment_content, created_at) VALUES (:e, :a, :c, NOW())"),
                                {"e": evidence_id, "a": current_analyst, "c": add_comment_text}
                            )
                            session.commit()
                        st.success("등록되었습니다.")
                        st.rerun()

with tab2:
    st.header("관리")
    st.caption("태그 마스터 관리") # 이미지의 소제목 스타일

    # 이미지처럼 좌우 2개 컬럼으로 분할
    col_left, col_right = st.columns([1, 1.2]) 

    # [왼쪽] 태그 추가 섹션
    with col_left:
        with st.container(border=True): # 깔끔한 카드 형태
            st.subheader("새 태그 추가")
            
            new_master_name = st.text_input("태그 이름", placeholder="예: important")
            st.write("색상")
            new_master_color = st.color_picker("색상 선택", "#E53E3E", label_visibility="collapsed")
            
            st.write("") # 여백
            if st.button("추가", use_container_width=True):
                if new_master_name:
                    with conn.session as session:
                        session.execute(
                            text("INSERT INTO tag_master (tag_name, color) VALUES (:n, :c)"),
                            {"n": new_master_name, "c": new_master_color}
                        )
                        session.commit()
                    st.success("태그 생성 완료")
                    st.rerun()
                else:
                    st.warning("태그 이름을 입력해주세요.")

    # [오른쪽] 기존 태그 목록 섹션
    with col_right:
        st.subheader("기존 태그 목록")
        
        # 태그 목록 가져오기
        master_df = conn.query("SELECT * FROM tag_master ORDER BY tag_id DESC", ttl=0)

        if master_df.empty:
            st.info("등록된 태그가 없습니다.")
        else:
            # 리스트 형태로 출력 (이미지와 비슷하게)
            for idx, row in master_df.iterrows():
                tid = row['tag_id']
                tname = row['tag_name']
                tcolor = row['color']

                # 한 행을 [색상점 | 이름 | 삭제버튼] 으로 나누기
                c_dot, c_name, c_btn = st.columns([0.2, 2, 0.5])
                
                with c_dot:
                    # HTML로 색상 점 찍기
                    st.markdown(f"<div style='margin-top:5px; width: 20px; height: 20px; background-color: {tcolor}; border-radius: 50%;'></div>", unsafe_allow_html=True)
                
                with c_name:
                    st.markdown(f"<div style='margin-top:5px; font-size:16px;'>{tname}</div>", unsafe_allow_html=True)
                
                with c_btn:
                    # 휴지통 아이콘 버튼
                    if st.button("🗑️", key=f"rm_master_{tid}"):
                        with conn.session as session:
                            # 연결된 데이터 먼저 삭제 후 마스터 삭제
                            session.execute(text("DELETE FROM evidence_tag WHERE tag_id=:i"), {"i": tid})
                            session.execute(text("DELETE FROM tag_master WHERE tag_id=:i"), {"i": tid})
                            session.commit()
                        st.rerun()
                
                st.divider() # 구분선 추가