# Gaussian Splatting 検証環境

## 概要

3D Gaussian Splatting用のDocker環境を構築しました。

## ファイル構成

```
gs/
├── Dockerfile           # Docker環境定義
├── docker-compose.yml   # Docker Compose設定
├── data/                # データセット格納ディレクトリ
│   └── tandt/          # Tanks and Temples データセット
│       └── train/      # サンプルシーン
├── results/             # 学習結果出力ディレクトリ
├── gaussian-splatting/  # オリジナル実装（参照用）
└── gsplat_repo/         # gsplatリポジトリ
```

## Docker環境

### 含まれるパッケージ

- CUDA 11.8
- PyTorch 2.7.1
- gsplat 1.5.3
- pycolmap
- fused-ssim
- その他依存パッケージ

### ビルド

```bash
cd /home/shuhei/work/SLAM_investigation/gs
docker build -t gaussian-splatting:latest .
```

### 動作確認

```bash
docker run --rm --gpus all gaussian-splatting:latest \
  python -c "import torch; import gsplat; print(f'PyTorch: {torch.__version__}'); print(f'CUDA: {torch.cuda.is_available()}'); print(f'gsplat: {gsplat.__version__}')"
```

## 使用方法

### 1. コンテナ起動（対話モード）

```bash
docker run -it --rm --gpus all \
  -v $(pwd)/data:/workspace/data \
  -v $(pwd)/results:/workspace/results \
  -p 8080:8080 \
  gaussian-splatting:latest \
  /bin/bash
```

### 2. 学習実行

```bash
# コンテナ内で
python /workspace/gsplat/examples/simple_trainer.py default \
  --data-dir /workspace/data/tandt/train \
  --result-dir /workspace/results/train \
  --max-steps 30000 \
  --data-factor 1
```

### 3. docker-composeを使用

```bash
docker-compose up -d
docker-compose exec gaussian-splatting /bin/bash
```

## データセット

### 利用可能なデータセット

- **Tanks and Temples**: `data/tandt/` (train, truck)
- **Deep Blending**: `data/db/` (drjohnson, playroom)

### 独自データの準備

1. 複数視点の画像を撮影
2. COLMAPでカメラパラメータを推定
3. 以下の構造で配置:

```
your_scene/
├── images/          # 入力画像
└── sparse/0/        # COLMAPの出力
    ├── cameras.bin
    ├── images.bin
    └── points3D.bin
```

## 既知の問題

### GPU互換性

- GTX 1070 Ti (Compute Capability 6.1) ではgsplatのJITコンパイルで問題が発生する場合があります
- 推奨: Compute Capability 7.0以上のGPU (RTX 2000シリーズ以降)

### 代替案

GPU互換性の問題がある場合:

1. **nerfstudioを使用**: gsplatをバックエンドとして使用
2. **Google Colabを使用**: 無料でGPUアクセス可能
3. **オリジナル実装を使用**: 古いCompute Capabilityでも動作する可能性

## 参考リンク

- [3D Gaussian Splatting (オリジナル)](https://github.com/graphdeco-inria/gaussian-splatting)
- [gsplat (Nerfstudio)](https://github.com/nerfstudio-project/gsplat)
- [3DGS Tutorial](https://3dgstutorial.github.io/)
