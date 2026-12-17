-- ClaimFlow (日常賠償責任 事故調査・損害査定報告システム)
-- MySQL 8.0 Schema & Realistic Bilingual (JA/KO) Seed Data

SET NAMES utf8mb4;

DROP TABLE IF EXISTS report_photo;
DROP TABLE IF EXISTS investigation_report;
DROP TABLE IF EXISTS incident_case;
DROP TABLE IF EXISTS insurer_company;
DROP TABLE IF EXISTS staff_member;

-- 1. 직원 계정 (현장조사관 USER / 심사역·데스크팀장 ADMIN)
CREATE TABLE staff_member (
    member_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    name VARCHAR(50) NOT NULL,
    name_ja VARCHAR(80),
    branch_name VARCHAR(80) NOT NULL,
    branch_name_ja VARCHAR(100),
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(30),
    role VARCHAR(20) NOT NULL DEFAULT 'USER',
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. 위탁 원수보험사 마스터 (일반 일배책 / 누수 일배책 자기부담금 정책 포함)
CREATE TABLE insurer_company (
    company_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    company_code VARCHAR(30) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    name_ja VARCHAR(100),
    general_deductible BIGINT NOT NULL DEFAULT 200000,
    leak_deductible BIGINT NOT NULL DEFAULT 500000,
    contact_dept VARCHAR(100),
    contact_dept_ja VARCHAR(100),
    contact_phone VARCHAR(30),
    sla_days INT NOT NULL DEFAULT 14,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. 일상배상책임 사건 접수 및 현장조사 일정 배당
CREATE TABLE incident_case (
    case_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    case_number VARCHAR(30) NOT NULL UNIQUE,
    company_id BIGINT NOT NULL,
    investigator_id BIGINT NOT NULL,
    incident_type VARCHAR(30) NOT NULL,
    policy_number VARCHAR(50) NOT NULL,
    insured_name VARCHAR(60) NOT NULL,
    victim_name VARCHAR(60) NOT NULL,
    victim_phone VARCHAR(30),
    incident_date DATE NOT NULL,
    due_date DATE NOT NULL,
    visit_start DATETIME,
    visit_end DATETIME,
    location VARCHAR(200) NOT NULL,
    location_ja VARCHAR(200),
    claimed_amount BIGINT NOT NULL DEFAULT 0,
    summary TEXT NOT NULL,
    summary_ja TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'RECEIVED',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_case_company FOREIGN KEY (company_id) REFERENCES insurer_company(company_id),
    CONSTRAINT fk_case_investigator FOREIGN KEY (investigator_id) REFERENCES staff_member(member_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. 현장조사 및 손해사정 보고서
CREATE TABLE investigation_report (
    report_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    case_id BIGINT NOT NULL UNIQUE,
    author_id BIGINT NOT NULL,
    actual_visit_date DATE NOT NULL,
    cause_detail TEXT NOT NULL,
    liability_opinion TEXT NOT NULL,
    damage_assessment_detail TEXT,
    assessed_amount BIGINT NOT NULL DEFAULT 0,
    liability_ratio INT NOT NULL DEFAULT 100,
    deductible_amount BIGINT NOT NULL DEFAULT 200000,
    approved_amount BIGINT NOT NULL DEFAULT 0,
    reviewer_id BIGINT,
    reviewer_comment TEXT,
    submitted_at DATETIME,
    reviewed_at DATETIME,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_report_case FOREIGN KEY (case_id) REFERENCES incident_case(case_id) ON DELETE CASCADE,
    CONSTRAINT fk_report_author FOREIGN KEY (author_id) REFERENCES staff_member(member_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. 현장 증빙 사진 다중 첨부 (1:N)
CREATE TABLE report_photo (
    photo_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    report_id BIGINT NOT NULL,
    photo_category VARCHAR(30) NOT NULL DEFAULT 'DAMAGE_SPOT',
    original_name VARCHAR(255) NOT NULL,
    saved_name VARCHAR(255) NOT NULL,
    caption VARCHAR(255),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_photo_report FOREIGN KEY (report_id) REFERENCES investigation_report(report_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================================
-- SEED DATA (All demo passwords: 1234 -> BCrypt encoded)
-- =====================================================================
INSERT INTO staff_member (user_id, password, name, name_ja, branch_name, branch_name_ja, email, phone, role) VALUES
('admin01', '$2a$10$2HDJO8WX83Kd492syEUmrOlh857D7x0BKzZu.BkF.c3KYlBlNib.G', '최심사', '崔 審査 (チェ・シムサ)', '배상책임 심사데스크', '賠償責任 審査デスク', 'admin01@claimflow.co.kr', '02-6200-1001', 'ADMIN'),
('inv01',   '$2a$10$2HDJO8WX83Kd492syEUmrOlh857D7x0BKzZu.BkF.c3KYlBlNib.G', '김광현', '金 侊賢 (キム・グァンヒョン)', '수도권 일상배상1팀', '首都圏 日常賠償第1チーム', 'kh.kim@claimflow.co.kr', '010-3412-8821', 'USER'),
('inv02',   '$2a$10$2HDJO8WX83Kd492syEUmrOlh857D7x0BKzZu.BkF.c3KYlBlNib.G', '박준호', '朴 俊浩 (パク・ジュンホ)', '수도권 일상배상1팀', '首都圏 日常賠償第1チーム', 'jh.park@claimflow.co.kr', '010-8910-4412', 'USER'),
('inv03',   '$2a$10$2HDJO8WX83Kd492syEUmrOlh857D7x0BKzZu.BkF.c3KYlBlNib.G', '이지은', '李 智恩 (イ・ジウン)', '영남권 일상배상2팀', '嶺南圏 日常賠償第2チーム', 'je.lee@claimflow.co.kr', '010-5521-9034', 'USER');

INSERT INTO insurer_company (company_code, name, name_ja, general_deductible, leak_deductible, contact_dept, contact_dept_ja, contact_phone, sla_days) VALUES
('INS-SF', '삼성화재 해상보험', 'サムスン火災海上保険', 200000, 500000, '장기일반보상1부', '長期一般補償第1部', '02-758-7100', 14),
('INS-HD', '현대해상 화재보험', '現代海上火災保険', 200000, 500000, '수도권배상보상센터', '首都圏賠償補償センター', '02-3701-8200', 14),
('INS-DB', 'DB손해보험', 'DB損害保険', 200000, 500000, '배상책임전담심사팀', '賠償責任専任審査チーム', '02-3011-3300', 10),
('INS-KB', 'KB손해보험', 'KB損害保険', 200000, 500000, '재물배상클레임부', '財物賠償クレーム部', '02-6900-2400', 14),
('INS-TM', '도쿄해상일동화재', '東京海上日動火災保険', 100000, 300000, '기업·개인배상심사과', '企業・個人賠償審査課', '02-318-5600', 14);

-- 12 Realistic Incident Cases across all 6 workflow statuses & SLA urgency buckets
INSERT INTO incident_case (case_number, company_id, investigator_id, incident_type, policy_number, insured_name, victim_name, victim_phone, incident_date, due_date, visit_start, visit_end, location, location_ja, claimed_amount, summary, summary_ja, status) VALUES
('CLM-2026-0101', 1, 2, 'WATER_LEAK', 'SF-DL-20258812', '정성훈', '오미영', '010-2214-7781',
 DATE_SUB(CURDATE(), INTERVAL 12 DAY), DATE_ADD(CURDATE(), INTERVAL 2 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 1 DAY), ' 10:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 1 DAY), ' 12:00:00'),
 '서울 송파구 가락동 헬리오시티 104동 1202호 (피해: 1102호)', 'ソウル特別市 松坡区 可楽洞 ヘリオシティ104棟1202号（被害：1102号）',
 4800000,
 '피보험자 세대 온수 분배기 밸브 노후 누수로 직하층(1102호) 거실 실크벽지, 석고보드 천장 및 시스템에어컨 기판 침수 피해 발생.',
 '被保険者宅の温水分配器バルブ老朽化による漏水で直下階（1102号）のリビング壁紙、石膏ボード天井およびシステムエアコン基板に浸水被害が発生。',
 'REVIEW_WAITING'),

('CLM-2026-0102', 2, 2, 'PET_BITE', 'HD-DL-20254190', '한소희', '강태우', '010-4982-1120',
 DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 1 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 1 DAY), ' 14:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 1 DAY), ' 16:00:00'),
 '경기 성남시 분당구 정자동 탄천 산책로 북단 300m 지점', '京畿道 城南市 盆唐区 亭子洞 炭川遊歩道 北端300m地点',
 1650000,
 '산책 중 반려견(중형견) 리드줄 이탈로 보행자 회피 과정에서 넘어지며 고가 누진다초점 안경 파손 및 캐시미어 코트 찢김 발생.',
 '散歩中の飼い犬（中型犬）のリード外れにより通行人が回避時に転倒し、遠近両用メガネ破損およびカシミヤコート裂傷が発生。',
 'UNDER_REVIEW'),

('CLM-2026-0103', 3, 2, 'WATER_LEAK', 'DB-DL-20250934', '윤재석', '김수진', '010-9918-3041',
 DATE_SUB(CURDATE(), INTERVAL 15 DAY), DATE_SUB(CURDATE(), INTERVAL 2 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 2 DAY), ' 10:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 2 DAY), ' 12:00:00'),
 '서울 마포구 상암동 월드컵파크 3단지 302동 804호', 'ソウル特別市 麻浦区 上岩洞 ワールドカップパーク3団地 302棟804号',
 3500000,
 '베란다 우수관 연결부 코킹 불량 및 세탁 배수 역류 복합 의심 건. 직하층 안방 붙박이장 곰팡이 및 마루 변색 피해 청구.',
 'ベランダ雨水管接合部のコーキング不良および洗濯排水逆流の複合疑い案件。直下階の寝室造り付け収納カビおよび床材変色被害の請求。',
 'INVESTIGATING'),

('CLM-2026-0104', 4, 2, 'PROPERTY_DAMAGE', 'KB-DL-20257721', '조현우', '갤러리리빙 압구정점', '02-541-9902',
 DATE_SUB(CURDATE(), INTERVAL 5 DAY), CURDATE(),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 2 DAY), ' 15:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 2 DAY), ' 17:00:00'),
 '서울 강남구 압구정로 백화점 본관 5층 리빙관 매장', 'ソウル特別市 江南区 狎鴎亭路 百貨店本館5階 リビング館売場',
 2200000,
 '피보험자의 미성년 자녀(8세)가 매장 내 진열된 수입 도자기 오브제를 가방으로 건드려 낙하 파손된 일상배상 사고.',
 '被保険者の未成年子女（8歳）が店舗内に陳列された輸入陶磁器オブジェに鞄を接触させ落下破損させた日常賠償事故。',
 'RECEIVED'),

('CLM-2026-0105', 1, 2, 'MOBILITY_CONTACT', 'SF-DL-20253310', '송민재', '박철수', '010-7741-5520',
 DATE_SUB(CURDATE(), INTERVAL 16 DAY), DATE_SUB(CURDATE(), INTERVAL 1 DAY),
 CONCAT(DATE_SUB(CURDATE(), INTERVAL 5 DAY), ' 14:00:00'), CONCAT(DATE_SUB(CURDATE(), INTERVAL 5 DAY), ' 16:00:00'),
 '경기 수원시 영통구 매탄동 아파트 단지 내 지상주차장 B구역', '京畿道 水原市 霊通区 梅灘洞 マンション団地内 地上駐車場B区域',
 1850000,
 '자전거 주행 중 브레이크 미숙으로 주차된 승용차(제네시스 G80) 우측 도어 2판 스크래치 및 찌그러짐 발생.',
 '自転車走行中のブレーキ操作未熟により駐車中の乗用車（G80）右側ドア2パネルに擦過傷および凹損が発生。',
 'SUPPLEMENT_REQ'),

('CLM-2026-0106', 5, 2, 'WATER_LEAK', 'TM-DL-20251205', '다나카 켄지', '이서연', '010-3329-8190',
 DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_SUB(CURDATE(), INTERVAL 6 DAY),
 CONCAT(DATE_SUB(CURDATE(), INTERVAL 15 DAY), ' 10:30:00'), CONCAT(DATE_SUB(CURDATE(), INTERVAL 15 DAY), ' 12:30:00'),
 '서울 용산구 한남동 리버뷰빌라 B동 301호 (피해: 201호)', 'ソウル特別市 龍山区 漢南洞 リバービューヴィラB棟301号（被害：201号）',
 4200000,
 '욕실 바닥 방수층 균열로 인한 아래층 드레스룸 천장 누수 및 의류 세탁·복구 비용 배상 청구 건.',
 '浴室床防水層の亀裂による階下ドレスルーム天井漏水および衣類クリーニング・復旧費用の賠償請求案件。',
 'APPROVED'),

('CLM-2026-0107', 2, 3, 'MOBILITY_CONTACT', 'HD-DL-20256601', '임도현', '서지훈', '010-6612-2091',
 DATE_SUB(CURDATE(), INTERVAL 18 DAY), DATE_SUB(CURDATE(), INTERVAL 4 DAY),
 CONCAT(DATE_SUB(CURDATE(), INTERVAL 12 DAY), ' 11:00:00'), CONCAT(DATE_SUB(CURDATE(), INTERVAL 12 DAY), ' 13:00:00'),
 '서울 서초구 반포한강공원 자전거도로 잠수교 남단 부근', 'ソウル特別市 瑞草区 盤浦漢江公園 自転車道路 潜水橋南端付近',
 2400000,
 '자전거 추월 중 보행자 겸용 구간에서 상대방 백팩과 접촉하여 맥북 프로 액정 파손 발생.',
 '自転車追い越し中に歩行者兼用区間で相手方のバックパックと接触し、ノートPC液晶破損が発生。',
 'APPROVED'),

('CLM-2026-0108', 3, 3, 'WATER_LEAK', 'DB-DL-20259102', '배수빈', '문정아', '010-5190-7712',
 DATE_SUB(CURDATE(), INTERVAL 7 DAY), DATE_ADD(CURDATE(), INTERVAL 6 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 3 DAY), ' 13:30:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 3 DAY), ' 15:30:00'),
 '경기 고양시 일산동구 장항동 호수마을 205동 1503호', '京畿道 高陽市 一山東区 獐項洞 湖水マウル205棟1503号',
 3100000,
 '싱크대 하부 직수 호스 체결 불량 누수로 아래층 주방 상부장 변형 및 도배 손상 발생.',
 'シンク下部直水ホース締結不良による漏水で階下キッチン吊戸棚の変形および壁紙損傷が発生。',
 'REVIEW_WAITING'),

('CLM-2026-0109', 4, 4, 'PET_BITE', 'KB-DL-20258011', '권나영', '최우식', '010-8123-0912',
 DATE_SUB(CURDATE(), INTERVAL 9 DAY), DATE_ADD(CURDATE(), INTERVAL 3 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 1 DAY), ' 11:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 1 DAY), ' 13:00:00'),
 '부산 해운대구 우동 센텀시티 야외 애견동반 테라스 카페', '釜山広域市 海雲台区 佑洞 センタムシティ屋外ペット同伴テラスカフェ',
 1950000,
 '반려견이 옆 테이블 손님의 카메라 스트랩을 물어 당겨 미러리스 렌즈 마운트 파손 발생.',
 '飼い犬が隣席客のカメラストラップを引っ張り、ミラーレスカメラのレンズマウント破損が発生。',
 'UNDER_REVIEW'),

('CLM-2026-0110', 1, 3, 'FIRE_SMOKE', 'SF-DL-20259940', '안성기', '홍석천', '010-3910-6400',
 DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_ADD(CURDATE(), INTERVAL 10 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 4 DAY), ' 10:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 4 DAY), ' 12:00:00'),
 '서울 종로구 평창동 단독주택단지 14-2호 (인접 세대 그을음)', 'ソウル特別市 鍾路区 平倉洞 戸建住宅団地14-2号（隣接世帯煤煙被害）',
 5600000,
 '주방 조리 중 부주의 소규모 실화로 외벽 배기구를 통해 인접 주택 창호 및 외벽 석재 그을음 오손 피해.',
 'キッチン調理中の不注意による小規模失火で外壁排気口を通じ隣接住宅サッシおよび外壁石材に煤煙汚損被害。',
 'RECEIVED'),

('CLM-2026-0111', 5, 2, 'PROPERTY_DAMAGE', 'TM-DL-20259981', '유진우', '성수로스터즈', '02-462-1180',
 DATE_SUB(CURDATE(), INTERVAL 4 DAY), DATE_ADD(CURDATE(), INTERVAL 8 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 3 DAY), ' 14:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 3 DAY), ' 16:00:00'),
 '서울 성동구 성수동2가 카페 매장 테라스 구역', 'ソウル特別市 城東区 聖水洞2街 カフェ店舗テラス区域',
 980000,
 '후진 보행 중 카페 강화유리 사이드 테이블을 넘어뜨려 상판 파손 발생.',
 '後退歩行中にカフェの強化ガラスサイドテーブルを転倒させ天板破損が発生。',
 'INVESTIGATING'),

('CLM-2026-0112', 2, 4, 'WATER_LEAK', 'HD-DL-20250118', '노승환', '장미란', '010-2091-4409',
 DATE_SUB(CURDATE(), INTERVAL 22 DAY), DATE_SUB(CURDATE(), INTERVAL 8 DAY),
 CONCAT(DATE_SUB(CURDATE(), INTERVAL 17 DAY), ' 14:00:00'), CONCAT(DATE_SUB(CURDATE(), INTERVAL 17 DAY), ' 16:00:00'),
 '경기 부천시 원미구 중동 미리내마을 901동 602호', '京畿道 富川市 遠美区 中洞 ミリネマウル901棟602号',
 2800000,
 '세탁실 배수 트랩 이탈로 아래층 다용도실 및 주방 천장 페인트 박리·도배 손상.',
 '洗濯室排水トラップ外れにより階下ユーティリティおよびキッチン天井塗装剥離・壁紙損傷。',
 'APPROVED');

-- Reports for submitted / under_review / supplement_req / approved cases
INSERT INTO investigation_report (case_id, author_id, actual_visit_date, cause_detail, liability_opinion, damage_assessment_detail, assessed_amount, liability_ratio, deductible_amount, approved_amount, reviewer_id, reviewer_comment, submitted_at, reviewed_at) VALUES
(1, 2, DATE_SUB(CURDATE(), INTERVAL 3 DAY),
 '열화상 카메라 및 청음식 누수탐지 결과, 1202호 싱크대 하부 온수 분배기 3번 밸브 패킹 파손으로 인한 지속 누수 확인. 공용배관 아닌 전용배관 구간으로 확인됨.',
 '전유부분 급수배관 관리상 하자로 민법 제758조(공작물 점유자·소유자 책임) 성립. 일상배상책임 특별약관 보상 대상이며 피보험자 책임비율 100% 적용 타당.',
 '1) 거실 천장 석고보드 2평 교체 및 실크도배: 2,450,000원 / 2) 시스템에어컨 메인보드 교체(감가 15% 반영): 1,750,000원 -> 합계 사정액 4,200,000원 (누수 자기부담금 500,000원 공제)',
 4200000, 100, 500000, 3700000, NULL, NULL, DATE_SUB(CURDATE(), INTERVAL 1 DAY), NULL),

(2, 2, DATE_SUB(CURDATE(), INTERVAL 2 DAY),
 '현장 CCTV 및 목격자 진술 확보. 피보험자 반려견 하네스 버클 파손으로 돌진하여 피해자가 피하다 보도블록 경계석에 넘어진 사실 확인.',
 '민법 제759조(동물의 점유자의 책임) 성립. 다만 피해자도 이어폰 착용 상태로 전방 주시 태만 일부 인정되어 피보험자 과실비율 85% 산정.',
 '1) 자이스 누진다초점 렌즈+테 구입영수증(사용 1년 경과 감가 20%): 960,000원 / 2) 코트 수선·복원비 견적: 440,000원 -> 사정 손해액 1,400,000원 × 85% - 일반 자기부담금 200,000원',
 1400000, 85, 200000, 990000, 1, '과실비율 85% 적용 근거 및 안경 구입 영수증 원본 대조 중.', DATE_SUB(CURDATE(), INTERVAL 1 DAY), NULL),

(5, 2, DATE_SUB(CURDATE(), INTERVAL 4 DAY),
 '단지 내 지상주차장 코너 구간에서 피보험자 자전거가 우측 주차 차량 도어에 접촉. 스크래치 길이 약 45cm 확인.',
 '피보험자 일방 과실(100%) 인정되나, 피해 차주가 청구한 공식 서비스센터 전체 판금·도장 견적 중 기존 문콕 손상 부위가 혼재됨.',
 '공식센터 견적 1,850,000원 중 기존 파손 부위 제외 1판 도장 인정 1,300,000원 산정 (자기부담금 200,000원 공제)',
 1300000, 100, 200000, 1100000, 1, '[보완요청] 기존 문콕 손상과 금번 사고 스크래치 경계를 구분할 수 있는 근접 접사 사진 및 공업사 비교견적서 1부를 추가 첨부하여 재제출 바랍니다.', DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_SUB(CURDATE(), INTERVAL 2 DAY)),

(6, 2, DATE_SUB(CURDATE(), INTERVAL 14 DAY),
 '301호 욕실 담수 테스트(24시간) 실시 결과 방수층 크랙을 통한 201호 드레스룸 천장 침투 확인. 방수 보수 완료 여부까지 현장 확인 완료.',
 '전유 욕실 방수 하자에 따른 법률상 배상책임 인정. 단, 건물 노후도(준공 18년) 및 피해 세대 환기 미흡 일부 참작하여 책임비율 90% 합의 완료.',
 '1) 드레스룸 천장 방수석고 및 도장 복구: 2,600,000원 / 2) 명품 의류 6점 전문 세탁·복원 실비: 1,200,000원 -> 사정액 3,800,000원 × 90% - 도쿄해상 누수 자기부담금 300,000원 = 3,120,000원',
 3800000, 90, 300000, 3120000, 1, '담수 테스트 증빙 및 피해자 합의서·감가 적용 적정함. 최종 지급 승인 종결 처리합니다.', DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_SUB(CURDATE(), INTERVAL 8 DAY)),

(7, 3, DATE_SUB(CURDATE(), INTERVAL 11 DAY),
 '사고 지점 도로 폭 및 파손된 맥북 프로 공식 서비스센터 수리 내역서 확인 완료.',
 '자전거 추월 시 안전거리 미확보 과실 90% 적용.',
 '애플 공인 수리비 영수증 1,980,000원 × 90% - 자기부담금 200,000원 = 1,582,000원',
 1980000, 90, 200000, 1582000, 1, '공인 수리 영수증 및 과실 산정 적정. 승인 완료.', DATE_SUB(CURDATE(), INTERVAL 8 DAY), DATE_SUB(CURDATE(), INTERVAL 6 DAY)),

(12, 4, DATE_SUB(CURDATE(), INTERVAL 16 DAY),
 '602호 세탁실 배수 트랩 이탈 현장 확인 및 502호 천장 함수율 측정(48%) 완료.',
 '전유 세탁 배수구 관리 소홀 과실 100% 인정.',
 '도배 및 석고 보수 실비 2,400,000원 - 누수 자기부담금 500,000원 = 1,900,000원',
 2400000, 100, 500000, 1900000, 1, '손해사정 내역 적정하여 지급 승인합니다.', DATE_SUB(CURDATE(), INTERVAL 12 DAY), DATE_SUB(CURDATE(), INTERVAL 10 DAY));

-- Sample Evidence Photos for Report #1 (CLM-2026-0101), #2 (CLM-2026-0102), #4 (CLM-2026-0106)
INSERT INTO report_photo (report_id, photo_category, original_name, saved_name, caption) VALUES
(1, 'CAUSE_ORIGIN',    'valve_leak_origin.svg',   'sample-leak-origin.svg',   '1202호 싱크대 하부 온수 분배기 3번 밸브 누수 확인 (열화상 42.8℃)'),
(1, 'DAMAGE_SPOT',     'ceiling_water_stain.svg', 'sample-ceiling-damage.svg','1102호 거실 천장 석고보드 침수 얼룩 및 에어컨 주변 박리'),
(1, 'ESTIMATE_RECEIPT','repair_estimate_101.svg', 'sample-estimate-doc.svg',  '인테리어 복구 견적서 및 시스템에어컨 서비스센터 부품 명세서'),
(2, 'DAMAGE_SPOT',     'glasses_damage.svg',      'sample-property-damage.svg','파손된 누진다초점 안경 렌즈 크랙 및 코트 우측 소매 손상 부위'),
(2, 'ESTIMATE_RECEIPT','optical_receipt.svg',     'sample-estimate-doc.svg',  '최초 안경 구입 영수증 및 수선비 견적 내역서'),
(4, 'SCENE_OVERVIEW',  'bathroom_water_test.svg', 'sample-leak-origin.svg',   '301호 욕실 24시간 담수 테스트 및 방수층 균열 부위 마킹'),
(4, 'DAMAGE_SPOT',     'dressroom_ceiling.svg',   'sample-ceiling-damage.svg','201호 드레스룸 천장 누수 피해 전경 (함수율 측정기 54.2%)'),
(4, 'ESTIMATE_RECEIPT','agreement_receipt.svg',   'sample-estimate-doc.svg',  '방수·도장 복구 내역서 및 세탁 복원 영수증 증빙');
