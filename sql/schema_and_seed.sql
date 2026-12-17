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
('CLM-2026-0101', 1, 2, 'WATER_LEAK', 'SF-DL-20258812', '鄭 成勲', '呉 美英', '010-2214-7781',
 DATE_SUB(CURDATE(), INTERVAL 12 DAY), DATE_ADD(CURDATE(), INTERVAL 2 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 1 DAY), ' 10:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 1 DAY), ' 12:00:00'),
 '서울 송파구 가락동 헬리오시티 104동 1202호 (피해: 1102호)', 'ソウル特別市 松坡区 可楽洞 ヘリオシティ104棟1202号（被害：1102号）',
 4800000,
 '피보험자 세대 온수 분배기 밸브 노후 누수로 직하층(1102호) 거실 실크벽지, 석고보드 천장 및 시스템에어컨 기판 침수 피해 발생.',
 '被保険者宅の温水分配器バルブ老朽化による漏水で直下階（1102号）のリビング壁紙、石膏ボード天井およびシステムエアコン基板に浸水被害が発生。',
 'REVIEW_WAITING'),

('CLM-2026-0102', 2, 2, 'PET_BITE', 'HD-DL-20254190', '韓 素希', '姜 泰宇', '010-4982-1120',
 DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 1 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 1 DAY), ' 14:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 1 DAY), ' 16:00:00'),
 '경기 성남시 분당구 정자동 탄천 산책로 북단 300m 지점', '京畿道 城南市 盆唐区 亭子洞 炭川遊歩道 北端300m地点',
 1650000,
 '산책 중 반려견(중형견) 리드줄 이탈로 보행자 회피 과정에서 넘어지며 고가 누진다초점 안경 파손 및 캐시미어 코트 찢김 발생.',
 '散歩中の飼い犬（中型犬）のリード外れにより通行人が回避時に転倒し、遠近両用メガネ破損およびカシミヤコート裂傷が発生。',
 'UNDER_REVIEW'),

('CLM-2026-0103', 3, 2, 'WATER_LEAK', 'DB-DL-20250934', '尹 在石', '金 秀珍', '010-9918-3041',
 DATE_SUB(CURDATE(), INTERVAL 15 DAY), DATE_SUB(CURDATE(), INTERVAL 2 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 2 DAY), ' 10:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 2 DAY), ' 12:00:00'),
 '서울 마포구 상암동 월드컵파크 3단지 302동 804호', 'ソウル特別市 麻浦区 上岩洞 ワールドカップパーク3団地 302棟804号',
 3500000,
 '베란다 우수관 연결부 코킹 불량 및 세탁 배수 역류 복합 의심 건. 직하층 안방 붙박이장 곰팡이 및 마루 변색 피해 청구.',
 'ベランダ雨水管接合部のコーキング不良および洗濯排水逆流の複合疑い案件。直下階の寝室造り付け収納カビおよび床材変色被害の請求。',
 'INVESTIGATING'),

('CLM-2026-0104', 4, 2, 'PROPERTY_DAMAGE', 'KB-DL-20257721', '趙 賢宇', 'ギャラリーリビング狎鴎亭店', '02-541-9902',
 DATE_SUB(CURDATE(), INTERVAL 5 DAY), CURDATE(),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 2 DAY), ' 15:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 2 DAY), ' 17:00:00'),
 '서울 강남구 압구정로 백화점 본관 5층 리빙관 매장', 'ソウル特別市 江南区 狎鴎亭路 百貨店本館5階 リビング館売場',
 2200000,
 '피보험자의 미성년 자녀(8세)가 매장 내 진열된 수입 도자기 오브제를 가방으로 건드려 낙하 파손된 일상배상 사고.',
 '被保険者の未成年子女（8歳）が店舗内に陳列された輸入陶磁器オブジェに鞄を接触させ落下破損させた日常賠償事故。',
 'RECEIVED'),

('CLM-2026-0105', 1, 2, 'MOBILITY_CONTACT', 'SF-DL-20253310', '宋 民宰', '朴 哲秀', '010-7741-5520',
 DATE_SUB(CURDATE(), INTERVAL 16 DAY), DATE_SUB(CURDATE(), INTERVAL 1 DAY),
 CONCAT(DATE_SUB(CURDATE(), INTERVAL 5 DAY), ' 14:00:00'), CONCAT(DATE_SUB(CURDATE(), INTERVAL 5 DAY), ' 16:00:00'),
 '경기 수원시 영통구 매탄동 아파트 단지 내 지상주차장 B구역', '京畿道 水原市 霊通区 梅灘洞 マンション団地内 地上駐車場B区域',
 1850000,
 '자전거 주행 중 브레이크 미숙으로 주차된 승용차(제네시스 G80) 우측 도어 2판 스크래치 및 찌그러짐 발생.',
 '自転車走行中のブレーキ操作未熟により駐車中の乗用車（G80）右側ドア2パネルに擦過傷および凹損が発生。',
 'SUPPLEMENT_REQ'),

('CLM-2026-0106', 5, 2, 'WATER_LEAK', 'TM-DL-20251205', '田中 健二', '李 瑞淵', '010-3329-8190',
 DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_SUB(CURDATE(), INTERVAL 6 DAY),
 CONCAT(DATE_SUB(CURDATE(), INTERVAL 15 DAY), ' 10:30:00'), CONCAT(DATE_SUB(CURDATE(), INTERVAL 15 DAY), ' 12:30:00'),
 '서울 용산구 한남동 리버뷰빌라 B동 301호 (피해: 201호)', 'ソウル特別市 龍山区 漢南洞 リバービューヴィラB棟301号（被害：201号）',
 4200000,
 '욕실 바닥 방수층 균열로 인한 아래층 드레스룸 천장 누수 및 의류 세탁·복구 비용 배상 청구 건.',
 '浴室床防水層の亀裂による階下ドレスルーム天井漏水および衣類クリーニング・復旧費用の賠償請求案件。',
 'APPROVED'),

('CLM-2026-0107', 2, 3, 'MOBILITY_CONTACT', 'HD-DL-20256601', '林 道賢', '徐 志勲', '010-6612-2091',
 DATE_SUB(CURDATE(), INTERVAL 18 DAY), DATE_SUB(CURDATE(), INTERVAL 4 DAY),
 CONCAT(DATE_SUB(CURDATE(), INTERVAL 12 DAY), ' 11:00:00'), CONCAT(DATE_SUB(CURDATE(), INTERVAL 12 DAY), ' 13:00:00'),
 '서울 서초구 반포한강공원 자전거도로 잠수교 남단 부근', 'ソウル特別市 瑞草区 盤浦漢江公園 自転車道路 潜水橋南端付近',
 2400000,
 '자전거 추월 중 보행자 겸용 구간에서 상대방 백팩과 접촉하여 맥북 프로 액정 파손 발생.',
 '自転車追い越し中に歩行者兼用区間で相手方のバックパックと接触し、ノートPC液晶破損が発生。',
 'APPROVED'),

('CLM-2026-0108', 3, 3, 'WATER_LEAK', 'DB-DL-20259102', '裵 秀彬', '文 貞雅', '010-5190-7712',
 DATE_SUB(CURDATE(), INTERVAL 7 DAY), DATE_ADD(CURDATE(), INTERVAL 6 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 3 DAY), ' 13:30:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 3 DAY), ' 15:30:00'),
 '경기 고양시 일산동구 장항동 호수마을 205동 1503호', '京畿道 高陽市 一山東区 獐項洞 湖水マウル205棟1503号',
 3100000,
 '싱크대 하부 직수 호스 체결 불량 누수로 아래층 주방 상부장 변형 및 도배 손상 발생.',
 'シンク下部直水ホース締結不良による漏水で階下キッチン吊戸棚の変形および壁紙損傷が発生。',
 'REVIEW_WAITING'),

('CLM-2026-0109', 4, 4, 'PET_BITE', 'KB-DL-20258011', '権 奈映', '崔 宇植', '010-8123-0912',
 DATE_SUB(CURDATE(), INTERVAL 9 DAY), DATE_ADD(CURDATE(), INTERVAL 3 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 1 DAY), ' 11:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 1 DAY), ' 13:00:00'),
 '부산 해운대구 우동 센텀시티 야외 애견동반 테라스 카페', '釜山広域市 海雲台区 佑洞 センタムシティ屋外ペット同伴テラスカフェ',
 1950000,
 '반려견이 옆 테이블 손님의 카메라 스트랩을 물어 당겨 미러리스 렌즈 마운트 파손 발생.',
 '飼い犬が隣席客のカメラストラップを引っ張り、ミラーレスカメラのレンズマウント破損が発生。',
 'UNDER_REVIEW'),

('CLM-2026-0110', 1, 3, 'FIRE_SMOKE', 'SF-DL-20259940', '安 聖基', '洪 錫天', '010-3910-6400',
 DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_ADD(CURDATE(), INTERVAL 10 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 4 DAY), ' 10:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 4 DAY), ' 12:00:00'),
 '서울 종로구 평창동 단독주택단지 14-2호 (인접 세대 그을음)', 'ソウル特別市 鍾路区 平倉洞 戸建住宅団地14-2号（隣接世帯煤煙被害）',
 5600000,
 '주방 조리 중 부주의 소규모 실화로 외벽 배기구를 통해 인접 주택 창호 및 외벽 석재 그을음 오손 피해.',
 'キッチン調理中の不注意による小規模失火で外壁排気口を通じ隣接住宅サッシおよび外壁石材に煤煙汚損被害。',
 'RECEIVED'),

('CLM-2026-0111', 5, 2, 'PROPERTY_DAMAGE', 'TM-DL-20259981', '柳 鎮宇', '聖水ロースターズ', '02-462-1180',
 DATE_SUB(CURDATE(), INTERVAL 4 DAY), DATE_ADD(CURDATE(), INTERVAL 8 DAY),
 CONCAT(DATE_ADD(CURDATE(), INTERVAL 3 DAY), ' 14:00:00'), CONCAT(DATE_ADD(CURDATE(), INTERVAL 3 DAY), ' 16:00:00'),
 '서울 성동구 성수동2가 카페 매장 테라스 구역', 'ソウル特別市 城東区 聖水洞2街 カフェ店舗テラス区域',
 980000,
 '후진 보행 중 카페 강화유리 사이드 테이블을 넘어뜨려 상판 파손 발생.',
 '後退歩行中にカフェの強化ガラスサイドテーブルを転倒させ天板破損が発生。',
 'INVESTIGATING'),

('CLM-2026-0112', 2, 4, 'WATER_LEAK', 'HD-DL-20250118', '盧 承煥', '張 美蘭', '010-2091-4409',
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
 '熱画像カメラおよび聴音式漏水探知の結果、1202号室シンク下部の温水分配器3番バルブパッキン破損による継続漏水を確認。共用配管ではなく専有配管区間であることを確認済。',
 '専有部分給水配管の管理瑕疵により民法第758条（工作物占有者・所有者責任）が成立。日常生活賠償責任特約の補償対象であり、被保険者責任割合100%の適用が妥当。',
 '1) リビング天井石膏ボード交換および壁紙張替: 2,450,000 KRW / 2) システムエアコン基板交換（減価15%反映）: 1,750,000 KRW → 査定損害額計 4,200,000 KRW（漏水免責金額 500,000 KRW 控除）',
 4200000, 100, 500000, 3700000, NULL, NULL, DATE_SUB(CURDATE(), INTERVAL 1 DAY), NULL),

(2, 2, DATE_SUB(CURDATE(), INTERVAL 2 DAY),
 '現場防犯カメラ映像および目撃者陳述を確保。被保険者の飼い犬のハーネスバックル破損による飛び出しで被害者が回避中に転倒した事実を確認。',
 '動物占有者責任が成立。ただし被害者側にも前方不注視が一部認められるため、被保険者の過失割合を85%として算定。',
 '1) 遠近両用眼鏡購入領収書（経年減価20%適用）: 960,000 KRW / 2) コート修繕見積: 440,000 KRW → 査定額 1,400,000 KRW × 85% - 一般免責 200,000 KRW',
 1400000, 85, 200000, 990000, 1, '過失割合85%の適用根拠および眼鏡購入領収書原本を照合中。', DATE_SUB(CURDATE(), INTERVAL 1 DAY), NULL),

(5, 2, DATE_SUB(CURDATE(), INTERVAL 4 DAY),
 'マンション地上駐車場コーナー区間にて被保険者の自転車が右側駐車車両のドアに接触。擦過傷（約45cm）を確認。',
 '被保険者の一方過失（100%）は認められるが、被害車両側の修理見積に既存のドアパンチ損傷部位が混在。',
 '正規ディーラー見積 1,850,000 KRW のうち既存損傷を除外した1パネル塗装費用 1,300,000 KRW を認定（免責 200,000 KRW 控除）',
 1300000, 100, 200000, 1100000, 1, '[差戻し] 既存損傷と本件接触傷の境界が判別できる接写写真、および修理工場の比較見積書1部を追加添付のうえ再提出してください。', DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_SUB(CURDATE(), INTERVAL 2 DAY)),

(6, 2, DATE_SUB(CURDATE(), INTERVAL 14 DAY),
 '301号室浴室の24時間湛水テストを実施した結果、防水層クラックから直下201号室ドレスルーム天井への浸水を確認。防水補修完了まで現場確認済。',
 '専有浴室の防水瑕疵による法律上の賠償責任を認定。ただし建物経年（築18年）および被害宅の換気状況を参酌し、責任割合90%にて示談合意完了。',
 '1) ドレスルーム天井防水石膏ボード・塗装復旧: 2,600,000 KRW / 2) 衣類6点の専門クリーニング復旧実費: 1,200,000 KRW → 査定額 3,800,000 KRW × 90% - 漏水免責 300,000 KRW = 3,120,000 KRW',
 3800000, 90, 300000, 3120000, 1, '湛水テスト証憑および被害者示談書・減価償却の適用が妥当であることを確認。最終支給承認・終結とする。', DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_SUB(CURDATE(), INTERVAL 8 DAY)),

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
(1, 'CAUSE_ORIGIN',    'valve_leak_origin.svg',   'sample-leak-origin.svg',   '1202号室 シンク下部 温水分配器3番バルブ漏水確認（熱画像 42.8℃）'),
(1, 'DAMAGE_SPOT',     'ceiling_water_stain.svg', 'sample-ceiling-damage.svg','1102号室 リビング天井 石膏ボード浸水染み・エアコン周辺剥離'),
(1, 'ESTIMATE_RECEIPT','repair_estimate_101.svg', 'sample-estimate-doc.svg',  '内装復旧見積書およびシステムエアコン部品交換明細書'),
(2, 'DAMAGE_SPOT',     'glasses_damage.svg',      'sample-property-damage.svg','破損した遠近両用メガネレンズおよびコート右袖の裂傷部位'),
(2, 'ESTIMATE_RECEIPT','optical_receipt.svg',     'sample-estimate-doc.svg',  '眼鏡購入領収書および修繕費見積内訳書'),
(4, 'SCENE_OVERVIEW',  'bathroom_water_test.svg', 'sample-leak-origin.svg',   '301号室 浴室24時間湛水テストおよび防水層亀裂マーキング'),
(4, 'DAMAGE_SPOT',     'dressroom_ceiling.svg',   'sample-ceiling-damage.svg','201号室 ドレスルーム天井漏水被害全景（含水率計 54.2%）'),
(4, 'ESTIMATE_RECEIPT','agreement_receipt.svg',   'sample-estimate-doc.svg',  '防水・塗装復旧内訳書およびクリーニング領収書証憑');
