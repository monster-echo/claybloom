import { sys } from 'cc';

export type Locale = 'zh-Hans' | 'en' | 'ja' | 'ko';

const LOCALE_ORDER: readonly Locale[] = ['zh-Hans', 'en', 'ja', 'ko'];
const LOCALE_STORAGE_KEY = 'claybloom_locale';

const MESSAGES: Record<Locale, Record<string, string>> = {
    'zh-Hans': {
        title: 'ClayBloom',
        start: '开始',
        continue: '继续 · 第 {level} 关',
        back: '返回',
        restart: '重开',
        pause: '暂停',
        pauseTitle: '已暂停',
        resume: '继续游戏',
        home: '返回主页',
        levels: '选关',
        levelsTitle: '选择关卡',
        levelLocked: '请先通关前置关卡',
        settings: '设置',
        settingsTitle: '设置',
        soundOn: '音效：开',
        soundOff: '音效：关',
        hapticsOn: '震动：开',
        hapticsOff: '震动：关',
        langName: '语言：简体中文',
        privacyTitle: '隐私政策',
        privacyBody:
            'ClayBloom 尊重并保护您的隐私。\n\n• 本应用无需注册账号，不收集您的姓名、手机号或通讯录等个人身份信息。\n• 游戏进度与偏好设置仅保存在您的设备本地。\n• 本应用包含激励视频广告（由您主动点击观看以获取游戏内清格帮助），不含任何内购或订阅。\n• 如有隐私相关问题，请通过应用商店开发者联系方式与我们联系。',
        gotIt: '我知道了',
        hud: '第 {level} 关  ·  花束 {bouquets}/{target}  ·  花瓣 {petals}',
        homeProgress: '第 {level} 关  ·  {theme}',
        homeMeta: '花瓣 {petals} · 花架 {unlocked}/{total}',
        winResult: '第 {level} 关完成',
        winSub: '花束 {bouquets}/{target}  ·  +{petals} 花瓣',
        nextLevel: '下一关',
        failResult: '空间不足 · 花束 {bouquets}/{target}',
        watchAdClear: '看广告清空 3 格',
        adLoading: '广告准备中，请稍后再试',
        combo: '连绽 ×{n}！',
        shelfUnlockedToast: '解锁新花架摆件！',
        pageInfo: '{page} / {total}',
        theme_1: '晨露花房',
        theme_2: '陶土工坊',
        theme_3: '向阳露台',
        theme_4: '微风花市',
        theme_5: '暮色温室',
        theme_6: '秘境花园',
    },
    en: {
        title: 'ClayBloom',
        start: 'Play',
        continue: 'Play · Lv.{level}',
        back: 'Back',
        restart: 'Restart',
        pause: 'Pause',
        pauseTitle: 'Paused',
        resume: 'Resume',
        home: 'Home',
        levels: 'Levels',
        levelsTitle: 'Select Level',
        levelLocked: 'Clear previous level to unlock',
        settings: 'Settings',
        settingsTitle: 'Settings',
        soundOn: 'Sound: ON',
        soundOff: 'Sound: OFF',
        hapticsOn: 'Haptics: ON',
        hapticsOff: 'Haptics: OFF',
        langName: 'Language: English',
        privacyTitle: 'Privacy Policy',
        privacyBody:
            'ClayBloom respects and protects your privacy.\n\n• No account registration is required, and we do not collect personal identity data.\n• Your level progress and preferences are stored locally on your device.\n• Optional rewarded video ads are shown only when you choose to watch them for in-game help. There are no in-app purchases or subscriptions.\n• For any privacy questions, please reach out via the store developer contact.',
        gotIt: 'Got It',
        hud: 'Lv.{level}  ·  {bouquets}/{target}  ·  ✿ {petals}',
        homeProgress: 'Level {level}  ·  {theme}',
        homeMeta: 'Petals {petals} · Shelf {unlocked}/{total}',
        winResult: 'Level {level} Clear!',
        winSub: 'Bouquets {bouquets}/{target}  ·  +{petals} Petals',
        nextLevel: 'Next Level',
        failResult: 'No Space · {bouquets}/{target}',
        watchAdClear: 'Watch Ad: Clear 3',
        adLoading: 'Ad loading, please try again',
        combo: 'Bloom ×{n}!',
        shelfUnlockedToast: 'New Greenhouse Ornament Unlocked!',
        pageInfo: '{page} / {total}',
        theme_1: 'Morning Greenhouse',
        theme_2: 'Clay Workshop',
        theme_3: 'Sunlit Terrace',
        theme_4: 'Breezy Market',
        theme_5: 'Twilight Conservatory',
        theme_6: 'Secret Garden',
    },
    ja: {
        title: 'ClayBloom',
        start: 'スタート',
        continue: 'つづける · Lv.{level}',
        back: '戻る',
        restart: 'やり直し',
        pause: '一時停止',
        pauseTitle: '一時停止',
        resume: '再開',
        home: 'ホーム',
        levels: 'ステージ',
        levelsTitle: 'ステージ選択',
        levelLocked: '前のステージをクリアして解放',
        settings: '設定',
        settingsTitle: '設定',
        soundOn: 'サウンド：オン',
        soundOff: 'サウンド：オフ',
        hapticsOn: '振動：オン',
        hapticsOff: '振動：オフ',
        langName: '言語：日本語',
        privacyTitle: 'プライバシーポリシー',
        privacyBody:
            'ClayBloom はお客様のプライバシーを尊重します。\n\n• アカウント登録は不要で、個人を特定できる情報は収集しません。\n• 進行状況や設定は端末内にのみ保存されます。\n• リワード広告はお客様が選択した場合のみ表示されます。アプリ内課金はありません。\n• お問い合わせはストアの開発者連絡先までご連絡ください。',
        gotIt: '了解',
        hud: 'Lv.{level}  ·  花束 {bouquets}/{target}  ·  花びら {petals}',
        homeProgress: 'ステージ {level}  ·  {theme}',
        homeMeta: '花びら {petals} · 花棚 {unlocked}/{total}',
        winResult: 'ステージ {level} クリア！',
        winSub: '花束 {bouquets}/{target}  ·  +{petals} 花びら',
        nextLevel: '次のステージ',
        failResult: '空きなし · 花束 {bouquets}/{target}',
        watchAdClear: '広告で3マス消去',
        adLoading: '広告を準備中…もう一度お試しください',
        combo: 'コンボ ×{n}！',
        shelfUnlockedToast: '新しい花棚アイテム解放！',
        pageInfo: '{page} / {total}',
        theme_1: '朝露の温室',
        theme_2: '粘土工房',
        theme_3: '陽だまりテラス',
        theme_4: 'そよ風の花市',
        theme_5: '夕暮れの温室',
        theme_6: '秘密の花園',
    },
    ko: {
        title: 'ClayBloom',
        start: '시작',
        continue: '계속 · Lv.{level}',
        back: '뒤로',
        restart: '다시하기',
        pause: '일시정지',
        pauseTitle: '일시정지',
        resume: '계속하기',
        home: '홈으로',
        levels: '레벨',
        levelsTitle: '레벨 선택',
        levelLocked: '이전 레벨을 클리어해 주세요',
        settings: '설정',
        settingsTitle: '설정',
        soundOn: '사운드: 켜짐',
        soundOff: '사운드: 꺼짐',
        hapticsOn: '진동: 켜짐',
        hapticsOff: '진동: 꺼짐',
        langName: '언어: 한국어',
        privacyTitle: '개인정보 처리방침',
        privacyBody:
            'ClayBloom은 사용자의 개인정보를 소중히 보호합니다.\n\n• 회원가입이 필요 없으며 개인 식별 정보를 수집하지 않습니다.\n• 게임 진행도와 설정은 기기 내부에만 저장됩니다.\n• 보상형 광고는 사용자가 직접 선택할 때만 표시되며 인앱 결제는 없습니다.\n• 문의 사항은 스토어 개발자 연락처로 연락해 주세요.',
        gotIt: '확인',
        hud: 'Lv.{level}  ·  꽃다발 {bouquets}/{target}  ·  꽃잎 {petals}',
        homeProgress: '레벨 {level}  ·  {theme}',
        homeMeta: '꽃잎 {petals} · 꽃선반 {unlocked}/{total}',
        winResult: '레벨 {level} 클리어!',
        winSub: '꽃다발 {bouquets}/{target}  ·  +{petals} 꽃잎',
        nextLevel: '다음 레벨',
        failResult: '공간 부족 · 꽃다발 {bouquets}/{target}',
        watchAdClear: '광고 보고 3칸 비우기',
        adLoading: '광고 준비 중입니다. 잠시 후 다시 시도하세요',
        combo: '콤보 ×{n}!',
        shelfUnlockedToast: '새 온실 장식 해금!',
        pageInfo: '{page} / {total}',
        theme_1: '아침 이슬 온실',
        theme_2: '점토 공방',
        theme_3: '햇살 테라스',
        theme_4: '산들바람 꽃시장',
        theme_5: '황혼의 온실',
        theme_6: '비밀의 정원',
    },
};

export function detectLocale(lang?: string): Locale {
    let raw = lang ?? '';
    if (!raw && typeof navigator !== 'undefined' && navigator) {
        raw =
            navigator.language ||
            (Array.isArray(navigator.languages) && navigator.languages[0] ? navigator.languages[0] : '') ||
            '';
    }
    if (!raw) {
        raw = sys.languageCode || sys.language || '';
    }
    raw = String(raw).toLowerCase();

    if (raw.startsWith('ja')) return 'ja';
    if (raw.startsWith('ko')) return 'ko';
    if (raw.startsWith('zh')) return 'zh-Hans';
    if (raw.startsWith('en')) return 'en';
    return raw ? 'en' : 'zh-Hans';
}

let currentLocale: Locale = detectLocale();

export function initLocale(): Locale {
    try {
        const saved = sys.localStorage?.getItem(LOCALE_STORAGE_KEY) as Locale | null;
        if (saved && MESSAGES[saved]) {
            currentLocale = saved;
            return currentLocale;
        }
    } catch {
        // Ignore storage errors
    }
    currentLocale = detectLocale();
    return currentLocale;
}

export function getLocale(): Locale {
    return currentLocale;
}

export function setLocale(locale: Locale): void {
    if (MESSAGES[locale]) {
        currentLocale = locale;
        try {
            sys.localStorage?.setItem(LOCALE_STORAGE_KEY, locale);
        } catch {
            // Ignore storage errors
        }
    }
}

export function cycleLocale(): Locale {
    const idx = LOCALE_ORDER.indexOf(currentLocale);
    const next = LOCALE_ORDER[(idx + 1) % LOCALE_ORDER.length];
    setLocale(next);
    return next;
}

export function t(key: string, params?: Record<string, string | number>): string {
    const table = MESSAGES[currentLocale] || MESSAGES['zh-Hans'];
    let text = table[key] ?? MESSAGES['zh-Hans'][key] ?? key;
    if (params) {
        for (const [k, v] of Object.entries(params)) {
            text = text.replace(new RegExp(`\\{${k}\\}`, 'g'), String(v));
        }
    }
    return text;
}
