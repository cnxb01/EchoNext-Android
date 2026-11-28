# EchoNext-Android

把 EchoMusicNext（Qt/QML + Rust 的桌面播放器）搬到 Android 的工程。

当前阶段：**可行性探测**。`probe.yml` 只回答两个决定性问题：

1. Qt 6.12 是否存在可用的 Android（arm64-v8a）构建？
2. Rust 工作区（echo-audio / echo-api / echo-ffi）能否交叉编译到 aarch64-linux-android？

探测结论写在运行产物的 `portability-report` 里，不外推。
