import { _decorator, Component, dynamicAtlasManager, profiler } from 'cc';
import {
    AudioKit,
    HapticsKit,
    LifecycleGuard,
    RewardedAdService,
    SafeAreaAdapter,
    StorageKit,
    StudioSplash,
    Toast,
    TransitionOverlay,
} from './shared';

const { ccclass } = _decorator;

interface GameSave {
    level: number;
    bestScore: number;
}

const SAVE_SCHEMA = {
    key: 'newgame_save',
    version: 1,
    createDefault: (): GameSave => ({ level: 1, bestScore: 0 }),
};

/**
 * Standard NORTHEND GAMES entry script template.
 * Pre-wired with:
 * - Animated studio splash (auto CN on WeChat/Douyin, global elsewhere)
 * - Background/foreground pause guard
 * - Safe area insets, anti-flicker transitions, haptics, versioned storage
 * - Rewarded-video-only monetization (per workspace policy)
 */
@ccclass('GameBootstrap')
export class GameBootstrap extends Component {
    private save!: GameSave;

    async start() {
        dynamicAtlasManager.enabled = false;
        profiler.hideStats();

        LifecycleGuard.init();
        AudioKit.init({ storagePrefix: 'newgame' });
        HapticsKit.init({ storagePrefix: 'newgame' });
        RewardedAdService.init({
            // Replace with real ad unit IDs before release
            iosAdUnitId: '',
            androidAdUnitId: '',
            wxAdUnitId: '',
            ttAdUnitId: '',
        });

        this.save = StorageKit.load(SAVE_SCHEMA);
        const safe = SafeAreaAdapter.getInsets();
        console.log('[GameBootstrap] Ready. Level:', this.save.level, 'SafeInsets:', safe);

        await StudioSplash.play({
            theme: 'light',
            region: 'auto',
            preloadTask: async () => {
                // Preload initial level / bundle assets in parallel with intro animation
            },
        });
    }

    public async switchToLevel(nextLevel: number) {
        await TransitionOverlay.run(async () => {
            this.save.level = nextLevel;
            StorageKit.save(SAVE_SCHEMA, this.save);
            // Rebuild level UI/board here under opaque cover (zero flicker)
        });
    }

    public async onWatchRewardedAd(placement: string): Promise<boolean> {
        const res = await RewardedAdService.show(placement);
        if (!res.rewarded) {
            Toast.show('Ad not ready, please try again');
            return false;
        }
        HapticsKit.impact('success');
        return true;
    }
}
