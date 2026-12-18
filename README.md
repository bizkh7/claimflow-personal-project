# ClaimFlow (クレームフロー)
> **日常生活賠償責任 事故調査・損害査定報告システム**  
> **일상배상책임보험 현장 사고조사 및 손해사정 보고 관리 시스템**

- **Developer**: 金 侊賢 (キム・グァンヒョン / 김광현)
- **Course**: AI活用Claude基盤Web開発者養成課程 第2期 (AI 활용 Claude 기반 웹 개발자 양성 과정 2기)
- **Portfolio (GitHub Pages)**: https://bizkh7.github.io/claimflow-personal-project/ (`docs/index.html` — 日本語 / 한국어 전환, 시연 영상 3편 및 4종 설계서 내장)

---

## 1. 프로젝트 소개 (Overview)

보험사 대기업 전용 손해사정·사고조사 전산 실무 경험을 바탕으로 설계한 **일상배상책임(누수·반려견·자전거/PM·기물파손·주택실화) 전담 사고조사 및 심사 결재 웹 애플리케이션**입니다.

### 핵심 기능
1. **역할 기반 인증·인가 (Spring Security + BCrypt)**: 현장조사관(`USER`)과 심사데스크 관리자(`ADMIN`) 권한 분리 및 비동기 사번 중복 검증
2. **제출기한 실시간 관리 및 사건 개요 대시보드**: `접수` · `현장조사중` · `심사대기` · `심사중` · `보완요청` · `승인종결` 6단계 상태와 **`기한임박(D-3 이내)` · `기한초과(OVERDUE)`** 실시간 판정
3. **조사관 현장방문 일정 중복 차단**: 동일 조사관에게 시간대가 교차(`visit_start < 신규종료 AND visit_end > 신규시작`)하는 현장조사 배당 시 서버 검증 차단
4. **손해사정 지급인정 보험금 자동 산출 & 다중 증빙사진 업로드**:
   - 원수보험사별 일반 대물 / 누수 사고 차등 자기부담금 자동 적용
   - `최종 지급인정 보험금 = max(0, round(사정손해액 × 책임비율%) - 자기부담금)` 서버 이중 계산
   - `List<MultipartFile>` + `UUID` 다중 현장 사진(원인부·피해부위·견적서) 첨부 관리
5. **심사 승인 / 보완요청(반려) 워크플로우 및 종결 잠금**: 승인 종결(`APPROVED`) 시 임의 수정·삭제 차단
6. **결재란 포함 A4 공문 조사보고서 출력 (`/cases/{id}/print`)**: 담당조사관·팀장·심사역 직인 결재란과 현장사진 첨부 대장이 포함된 인쇄/PDF 전용 레이아웃
7. **일본어(기본) · 한국어 다국어 실시간 전환 (`CookieLocaleResolver`)**

---

## 2. 기술 스택 (Tech Stack)

| 구분 | 기술 |
| :--- | :--- |
| **Backend** | Java 21, Spring Boot 4.0.9, Spring Security, Spring Validation, MyBatis 4.0.1, Lombok |
| **Frontend** | Thymeleaf (SSR), Basecoat (`shadcn/ui` CSS), Pretendard / Noto Sans JP, Print CSS (`@media print`), i18n (`JA` / `KO`) |
| **Database** | MySQL 8.0 (`utf8mb4`) |
| **Cloud Target** | AWS EC2 (Ubuntu 26.04 LTS), AWS RDS (MySQL), AWS S3 (Evidence Storage) |

---

## 3. 로컬 실행 방법 (Quick Start)

1. **MySQL 스키마 및 시연 데이터 적재**:
   ```sql
   -- MySQL Workbench에서 sql/schema_and_seed.sql 실행
   ```
2. **애플리케이션 실행** (`http://localhost:8082`):
   - IntelliJ IDEA에서 `D:\coding\claimflow` 열기 ➔ `ClaimflowApplication.java` 실행 (`▶`)
3. **시연용 로그인 계정**:
   - **현장조사관 (`USER`)**: `inv01` / `1234` (김광현 / 金 侊賢)
   - **심사데스크 팀장 (`ADMIN`)**: `admin01` / `1234` (최심사 / 崔 審査)

---

## 4. GitHub Pages 포트폴리오 배포 방법

1. 본 프로젝트를 GitHub 새 저장소(예: `claimflow-personal-project`)에 Push 합니다.
2. GitHub 저장소 상단 **`Settings`** ➔ 좌측 **`Pages`** 메뉴로 이동합니다.
3. **Build and deployment** ➔ Branch를 **`main`**, 폴더를 **`/docs`** 로 선택하고 **Save**를 누릅니다.
4. 약 1분 뒤 `https://<본인깃허브아이디>.github.io/claimflow-personal-project/` 주소로 발표 슬라이드 및 4종 설계서 포트폴리오가 공개됩니다!
