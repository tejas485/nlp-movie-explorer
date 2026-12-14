# NLP Movie Explorer — Technical Guide

This document describes the app's structure, data flow, local dataset setup, optional Qwen model setup, and development workflow.

## 1. Technology stack

- **Flutter / Dart** — cross-platform UI and application logic.
- **CSV parsing** — reads movie and credits records from local assets.
- **Local persistence** — stores app preferences, favorites, and search history on the device.
- **NLP search logic** — processes user prompts and ranks/matches movie catalogue fields using the project's current text-matching logic.
- **llamadart (0.28.x)** — local GGUF model runtime experiment for Qwen, where supported and correctly configured.

> Important architecture note: Qwen is a generative instruction model, not a sentence-embedding model. The current search/recommendation mechanism should not be described as vector-semantic retrieval unless a separate embedding model and vector index are implemented and used.

## 2. High-level workflow

```mermaid
flowchart TD
    A[User enters natural-language request] --> B[Flutter chat/search UI]
    B --> C[Query processing / NLP engine]
    C --> D[Normalize or expand query terms]
    D --> E[Match query against movie catalogue fields]
    E --> F[Calculate relevance / match score]
    F --> G{Score passes configured threshold?}
    G -->|Yes| H[Rank and show matching movie cards]
    G -->|No| I[Show no-match or low-confidence message]
    H --> J[Movie detail panel / favorites]
    J --> K[Local persistence: favorites, history, preferences]
    C -. optional local model .-> L[Qwen2.5-0.5B-Instruct via llamadart]
    L -. query interpretation or reformulation .-> D
```

### Recommendation pipeline

1. **Input:** user types a query such as “horror movie”, “a movie with ghosts”, or a title/director/genre phrase.
2. **Query handling:** the NLP/search layer normalizes text and may apply query interpretation or expansion.
3. **Catalogue matching:** query terms are compared with fields available in the loaded movie records (such as title, overview, genres, keywords, cast, and crew, depending on fields parsed by the loader).
4. **Scoring:** candidates receive a relevance/match score from the current matching implementation.
5. **Threshold:** the user-configurable precision constraint can filter out candidates below the chosen cutoff. A strict threshold can cause no results for broad or conversational prompts.
6. **Results:** matching movies are presented in the Discover Engine carousel/cards.
7. **Details and user state:** users can inspect extended metadata, favorite movies, switch themes, and review search history.

This is currently a prototype content/metadata search pipeline. It is not collaborative filtering and does not learn a trained preference profile from a population of users.

## 3. Dataset download

### Kaggle source

**Dataset page:** [TMDB 5000 Movie Dataset — Kaggle](https://www.kaggle.com/datasets/tmdb/tmdb-movie-metadata)

The classic dataset download contains two CSV files:

- `tmdb_5000_movies.csv`
- `tmdb_5000_credits.csv`

Kaggle may require you to sign in and accept the dataset's terms before downloading. The files are sourced from TMDb and the Kaggle page notes that the dataset is not endorsed or certified by TMDb.

### Expected local placement

From the repository root, create/verify this folder:

```text
frontend/
└── assets/
    └── data/
        ├── tmdb_5000_movies.csv
        └── tmdb_5000_credits.csv
```

Steps:

1. Open the Kaggle dataset page and download the dataset archive.
2. Extract the archive locally.
3. Copy the two CSV files into `frontend/assets/data/`.
4. Ensure filenames match the names expected by the loader exactly (case and underscores matter).
5. Ensure the assets are declared in `frontend/pubspec.yaml`, for example:

```yaml
flutter:
  assets:
    - assets/data/tmdb_5000_movies.csv
    - assets/data/tmdb_5000_credits.csv
```

6. From the `frontend/` directory, run:

```powershell
flutter clean
flutter pub get
flutter run
```

If the app reports that it cannot load `assets/data/tmdb_5000_movies.csv`, check the file path, exact filename, `pubspec.yaml` indentation/asset declarations, and whether `flutter pub get` was rerun after changing assets.

### Large dataset handling

Some alternative TMDB exports (for example, a file named `TMDB_movie_dataset_v11.csv`) can be hundreds of megabytes. Do not commit such files to ordinary GitHub Git history; GitHub rejects individual files over 100 MB.

Keep large data locally and use `.gitignore`, or consider Git LFS / a separate data distribution process if sharing is necessary. The repository should include code and clear instructions, not a giant CSV by default.

## 4. Optional local Qwen model

### Model page and downloads

- **Official Qwen model family / model card:** [Qwen2.5-0.5B-Instruct](https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct)
- **GGUF repository for local llama.cpp-compatible runtimes:** [Qwen2.5-0.5B-Instruct-GGUF](https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF)
- **ONNX community export (different runtime path):** [Qwen2.5-0.5B-Instruct ONNX Community](https://huggingface.co/onnx-community/Qwen2.5-0.5B-Instruct)

For the Flutter `llamadart` experiment, download a **GGUF** file, not the ONNX export. A practical quantized option is:

`qwen2.5-0.5b-instruct-q4_k_m.gguf`

The Hugging Face GGUF repository lists multiple quantizations. Choose one file only; the repository itself contains several variants.

### Suggested local folder

```text
frontend/
└── models/
    └── qwen2.5-0.5b-instruct-q4_k_m.gguf
```

The model is intentionally excluded from Git. Add `frontend/models/` and `*.gguf` to `.gitignore`.

### Download using the Hugging Face website

1. Open the GGUF model repository.
2. Select the desired `.gguf` file from the Files list.
3. Download that individual file.
4. Place it in `frontend/models/`.

### Download using Hugging Face CLI (optional)

Install the CLI:

```powershell
python -m pip install -U "huggingface_hub[cli]"
```

Then download the selected file:

```powershell
hf download Qwen/Qwen2.5-0.5B-Instruct-GGUF qwen2.5-0.5b-instruct-q4_k_m.gguf --local-dir frontend/models
```

If your installed CLI does not support the `hf download` command, use the Hugging Face website or consult the current Hugging Face CLI documentation.

### Runtime caveat

A model file saved in the project folder is not automatically accessible as a filesystem path on every Flutter target. Desktop can use a local path more directly; Android/iOS generally need the model placed in app-accessible storage (for example, app documents/support directory or an import/download flow). Web has different runtime constraints and model loading behavior.

The code must be configured to load the real path on the target platform. Merely downloading the GGUF file does not mean Qwen is active in the app. Verify the model load status and test inference on each target.

## 5. Flutter setup

Prerequisites:

- Flutter SDK installed and available on `PATH`
- Dart SDK bundled with Flutter
- Git
- Dataset CSVs in the expected asset location (for full catalogue testing)
- Optional GGUF model file for local model experimentation

From the repository root:

```powershell
cd frontend
flutter doctor
flutter pub get
flutter analyze
flutter run
```

For a release build, use the target platform's Flutter build command, for example:

```powershell
flutter build windows
flutter build apk
flutter build web
```

Build support for the optional local model depends on the runtime/plugin's platform support and any platform-specific setup. Check the `llamadart` documentation and the project's dependencies before treating every target as model-enabled.

## 6. Troubleshooting

### “Could not load TMDB CSV assets”

- Confirm both CSVs exist in `frontend/assets/data/`.
- Check exact filenames against the asset loader.
- Confirm the paths are listed under `flutter: assets:` in `pubspec.yaml`.
- Run `flutter pub get` and restart the app after changing assets.
- If files are intentionally omitted from Git, download and place them locally before running the full-catalogue version.

### “No matches found hitting your accuracy threshold”

- Confirm the full catalogue loaded; the sample catalogue is only a fallback.
- Try a more specific query (for example, “supernatural horror with ghosts”).
- Lower the match precision threshold in the settings panel.
- Review whether the current matching logic supports broad genre intent, synonyms, and conversational phrasing. A future version can add explicit genre intent parsing, synonym expansion, embeddings, or a more flexible fallback ranking.

### Qwen does not load / generate

- Confirm the GGUF model file is present and is the correct format.
- Confirm the runtime receives a valid device-accessible file path.
- Check the installed `llamadart` version and its platform setup.
- Test on a supported native target before expecting browser inference.
- The Qwen model is optional and should not prevent ordinary catalogue matching if the app is designed to fall back gracefully.

## 7. Data, licensing, and attribution

- Kaggle dataset page: [TMDB 5000 Movie Dataset](https://www.kaggle.com/datasets/tmdb/tmdb-movie-metadata)
- TMDb: [https://www.themoviedb.org/](https://www.themoviedb.org/)
- Qwen2.5 model card: [Qwen2.5-0.5B-Instruct](https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct)
- GGUF model files: [Qwen2.5-0.5B-Instruct-GGUF](https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF)

Check the respective dataset/model license and terms before redistribution. The repository does not ship the large dataset or model weights.

## 8. Current implementation vs future work

Implemented in the prototype: Flutter discovery interface, movie cards/details, favorites, search history, theme/accent controls, configurable matching threshold, CSV loader/sample fallback, and NLP/search processing.

Potential next steps: semantic embeddings and vector index, improved query intent/entity extraction, conversational refinement, recommendation explanations, explicit genre filters, user-feedback-based ranking, model import/download management, dataset validation, automated relevance tests, and platform-specific inference hardening.
