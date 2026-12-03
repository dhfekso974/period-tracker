# 周期记录（经期记录与预测）

单人使用、纯本地存储的 Android 经期记录 App。基于开源项目 Menstrudel（`J-shw/Menstrudel`）的模块划分思路，用更精简的依赖重新实现。

## 已实现功能

- 经期开始 / 结束分开记录，可编辑、删除
- 症状标签、心情、自由备注、照片
- 下次经期预测：**日期区间 + 可信度**，算法为「去异常 + 近期加权」
- 周期不规律时自动放宽预测区间
- 月历视图（经期 / 预测区间 / 今日高亮）、历史记录列表
- 周期长度趋势、月度横向对比、症状频次
- 4 套内置主题 + 自定义主题色
- Android 系统通知，提前天数可调，通知文案不含敏感词
- JSON 备份导出
- 首次使用引导设置

## 本地编译

需要 Flutter 3.x + Android SDK + JDK 17。

```bash
flutter create --platforms=android .   # 首次生成平台脚手架
cp android_manifest.xml android/app/src/main/AndroidManifest.xml
flutter pub get
flutter build apk --release
```

产物：`build/app/outputs/flutter-apk/app-release.apk`

## 用 GitHub Actions 云端编译（无需本地环境）

1. 在 GitHub 新建一个空仓库（例如 `period-tracker`）。
2. 把本目录所有文件上传到该仓库的 `main` 分支。
3. 打开仓库的 **Actions** 页面，等待 `Build Android APK` 工作流跑完。
4. 在工作流运行详情页底部 **Artifacts** 下载 `period-tracker-apk`，解压得到 APK。
5. 把 APK 传到 Android 手机，允许「安装未知来源应用」后安装。

也可以在工作流页面点 **Run workflow** 手动触发。

## 数据说明

所有数据保存在设备本地（SharedPreferences + 应用文档目录），不会上传。
照片以文件形式保存在应用文档目录的 `photos/` 下。
导出 JSON 文件也在应用文档目录，可用文件管理器找到。

## 免责声明

本工具仅用于个人记录与参考，不构成医疗建议。如有健康疑问请咨询专业医生。
