# NORTHEND GAMES · Cocos Creator 3.8.6 新项目起手模板

## 开新游戏 3 步走

1. 复制本目录为新项目：
   ```bash
   cp -R _templates/cocos-386-starter MyNewGame
   ```
2. 修改 `MyNewGame/package.json` 的 `name` 与 `MyNewGame/brand.json` 的 `title` / `bgColor`；
3. 用 Cocos Creator 3.8.6 打开 `MyNewGame`，新建 `Main.scene` 并挂上 `GameBootstrap.ts` 即可开发。

## 构建后统一命令

```bash
python3 shared/build-tools/sync_kit.py MyNewGame
python3 shared/build-tools/apply_brand_splash.py MyNewGame
python3 shared/build-tools/check_release.py MyNewGame
```
