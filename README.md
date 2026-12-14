# NLP Movie Explorer

> A Flutter-based movie discovery and recommendation prototype that explores natural-language search, content-based matching, and a personalized movie browsing experience.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev/)
[![Status](https://img.shields.io/badge/Project-Prototype-orange)]()

## Overview

**NLP Movie Explorer** is a cross-platform Flutter prototype for exploring movies through conversational-style search prompts rather than only conventional title searches. It combines a movie catalogue, query matching, movie detail views, favorites, search history, and user interface customization.

The project is a practical exploration of how natural-language processing and local AI models could make movie discovery more expressive. It is not presented as a production-grade recommendation platform or a fully trained personalized recommender.

## Implemented features

- **Discover Engine** — browse movie cards and search using phrases, genres, themes, or movie-related terms.
- **Movie details panel** — inspect plot overview, runtime, director, cast, and available metadata.
- **Favorites Vault** — save movies locally for later.
- **Search history** — retain recent search prompts and revisit them.
- **Theme controls** — toggle night mode and choose an accent palette.
- **Match precision control** — adjust the match threshold used by the current search/matching logic.
- **Archive auto-clean setting** — configure the retention option exposed in the settings panel.
- **TMDB CSV catalogue loader** — load movie and credits data from local CSV assets, with a small sample catalogue fallback for development.
- **Local NLP/LLM experimentation** — project code includes query-processing and local Qwen model integration experiments; model inference depends on the local model file and supported runtime setup.

## Screenshots

Place the screenshots in a repository folder named `screenshots/` and use these filenames (or update the paths below to match your filenames):

| Discover / search |
|---|
| <img width="1920" height="1080" alt="Home Screen" src="https://github.com/user-attachments/assets/7bbc53e8-9b95-4c6c-9e51-8ef6fdfbc429" />
 |

| Settings / theme |
|---|
| <img width="1917" height="912" alt="Settings" src="https://github.com/user-attachments/assets/d48766b5-ba3b-470b-8b6e-fe539d2236ef" />
 |

| Light theme |
|---|
| <img width="935" height="468" alt="Screenshot 2026-12-13 202648" src="https://github.com/user-attachments/assets/cfa41152-8458-4c74-9072-2533c1a934a1" />
 |

| Movie details |
|---|
| <img width="1917" height="912" alt="Screenshot 2026-12-13 202452" src="https://github.com/user-attachments/assets/d48766b5-ba3b-470b-8b6e-fe539d2236ef" />
 |

| Favorites / history |
|---|
| <img width="1920" height="1080" alt="Screenshot 2026-12-14 112732" src="https://github.com/user-attachments/assets/03dd3e29-68d3-4e8a-b617-dc3ed10c6cb1" />
 |

| Search result example |
|---|
| <img width="1920" height="1080" alt="Screenshot 2026-12-14 110549" src="https://github.com/user-attachments/assets/1ff83047-a3c1-419e-8ed2-7450e23505dc" />
 |

## Prototype status and limitations

This is a **prototype / learning project**. Current behavior depends on the local catalogue being loaded correctly and on the search logic's matching thresholds.

- The bundled sample catalogue is only a fallback; it is not the full TMDB dataset.
- Large movie datasets and model weights are intentionally not committed to GitHub.
- A natural-language prompt may return weak or no results if the catalogue is missing, the terms do not match its metadata, or the configured threshold is too restrictive.
- A small Qwen model can assist with interpreting or reformulating prompts, but it does not itself guarantee accurate movie recommendations.
- The current approach is primarily content/metadata-based; it does not use collaborative filtering from user watch histories or a production-scale user preference model.
- The TMDB dataset is community-maintained and may contain missing or inconsistent metadata.

## Potential future improvements

- Replace keyword-heavy matching with dedicated sentence embeddings and semantic vector search.
- Add genre/entity intent extraction, synonym expansion, and natural-language filters.
- Use conversational context to refine results: “more like the second one”, “less scary”, or “with a stronger mystery”.
- Add user feedback signals (like/dislike, watched, not interested) and preference-aware ranking.
- Add robust dataset import, validation, indexing, and clear loading/error states.
- Add optional model download/import UI, model status, and platform-specific inference checks.
- Add poster artwork, accessibility improvements, responsive layouts, and recommendation explanations.
- Add automated tests and benchmark query sets to measure relevance.

## Repository structure

```text
.
├── README.md                 # Project overview (this file)
├── frontend/
│   ├── README.md             # Technical setup, data/model workflow
│   ├── lib/                  # Flutter application source
│   ├── assets/data/           # Local CSV catalogue files (not all committed)
│   └── ...
└── screenshots/               # App screenshots (add these to the repo)
```

## Getting started

See [`frontend/README.md`](frontend/README.md) for Flutter setup, dataset placement, optional model downloads, and technical workflow.

## Data and model acknowledgements

- Movie metadata: [TMDB 5000 Movie Dataset on Kaggle](https://www.kaggle.com/datasets/tmdb/tmdb-movie-metadata). This dataset is derived from TMDb and is not endorsed or certified by TMDb.
- Language model: [Qwen2.5-0.5B-Instruct GGUF on Hugging Face](https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF).
- Flutter: [flutter.dev](https://flutter.dev/)

Please review the dataset and model licenses/terms before redistribution. This repository does not include large dataset files or model weights.

## Author

**Tejas Mali**  
GitHub: [@tejas485](https://github.com/tejas485)

## Disclaimer

This project is an educational prototype for experimenting with Flutter, local movie metadata, natural-language search, and on-device/local AI workflows. Recommendation quality and platform model compatibility are not guaranteed.
