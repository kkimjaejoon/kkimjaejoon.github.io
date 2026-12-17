# kimjaejoon.work

김재준 포트폴리오 사이트. GitHub Pages가 Jekyll로 자동 빌드한다 — 푸시하면 1~2분 뒤 반영.

## 새 작품 추가하기

**1. 사진·영상 넣기** — `assets/works/작품이름/` 폴더를 만들고 넣는다.

```
assets/works/new-mv/
├── 01.jpg, 02.jpg, ...   ← 스틸. 파일 이름 순서대로 표시됨
├── snippet.mp4           ← 메인 그리드에 자동재생되는 짧은 영상
└── snippet.jpg           ← 영상 로딩 전 보이는 이미지 (없으면 스크립트가 만들어줌)
```

- 작품이름은 영문 소문자·하이픈으로 (`new-mv`). 이게 그대로 주소가 됨 → `kimjaejoon.work/work/new-mv.html`
- 사진을 페이지에서 숨기고 싶으면 이름 앞에 `_` 붙이기 (`_06.jpg`)

**2. 용량 줄이기 — 커밋하면 자동** (원본은 따로 보관하고 복사본을 넣을 것)

커밋할 때 pre-commit hook이 이번 커밋에 들어간 작품 폴더를 알아서 줄여준다.
사진은 긴 변 2000px, 스니펫은 가로 1280px. PNG·HEIC·MOV도 JPG·MP4로 변환.
무거운 원본은 git에 아예 기록되지 않음.

- 새 컴퓨터에서 레포를 받았다면 처음 한 번만: `git config core.hooksPath .githooks`
- 영상 변환에 ffmpeg 필요: `brew install ffmpeg`
- 수동 실행: `./scripts/optimize-media.sh new-mv` (전체는 `--all`)
- 최적화 없이 커밋: `git commit --no-verify`

**3. 작품 정보 파일 만들기** — `_works/new-mv.md` (파일 이름 = 폴더 이름)

```markdown
---
title: "작품 제목"
slug: new-mv                 # 주소·폴더 이름. 파일 이름과 같게 (없으면 파일 이름을 씀)
artist: "아티스트"          # 없으면 줄 삭제
category: Music Video       # 메인 필터: Commercial / Music Video / Documentary / Narrative
aspect: "16/9"              # 영상 비율 (가로/세로). 메인 카드·영상 플레이어·스틸이 모두 이 비율로 표시됨
year: 2026
type: Music Video
role: Director, DP, Editor
videos:
  - https://youtu.be/XXXXXXXXXXX   # 유튜브/비메오 주소 그대로 붙여넣기. 여러 개 가능
---
작품 설명은 여기에 그냥 글로 쓴다. 없으면 비워둬도 됨.
```

**4. 커밋 & 푸시** — 끝. 메인 그리드, 작품 페이지, 공유 미리보기(OG), sitemap 전부 자동.

## 웹에서 편집하기 (Pages CMS)

코드 없이 브라우저에서 작품과 사이트 설정을 고칠 수 있다. 설정은 `.pages.yml`.

1. https://app.pagescms.org 에서 GitHub로 로그인 → 이 레포 선택
2. **작품**: 목록에서 골라 고치거나 "새 작품"으로 추가. "주소·폴더 이름"(slug)이 페이지 주소와 사진 폴더 이름이 된다. 저장하면 바로 커밋되고 1~2분 뒤 사이트 반영
3. **작품 사진·영상**: slug와 같은 이름의 폴더(예: `new-mv`)를 만들고 스틸·`snippet.mp4`를 올린다
4. **사이트 설정**: 이름 아래 한 줄, 하단 문구, Worked with, 연락처

웹에서 올린 사진·영상은 main에 들어오면 GitHub Action(`.github/workflows/optimize-media.yml`)이
맥의 pre-commit hook과 같은 스크립트로 줄여서 다시 커밋한다. 그래서 웹에서 저장한 뒤 맥에서 작업할 땐 먼저 `git pull`.
한 파일 50MB까지 올릴 수 있고, 올린 원본은 git 기록에 남으니 가능하면 줄인 파일을 올리는 게 좋다. HEIC는 JPG로 바꿔서.

## 선택 항목

| 항목 | 설명 |
| --- | --- |
| `client: "브랜드명"` | 광고 작업의 클라이언트 (작품 페이지 크레딧에 표시) |
| `video_aspect: "16/9"` | 유튜브/비메오 플레이어 비율이 `aspect`(메인 카드 비율)와 다를 때 |
| `stills: 9` | 작품 페이지 스틸 장수 (기본 6장, 파일 이름 순서) |
| `hidden: true` | 메인 그리드에서 숨김 (페이지 주소는 살아있음) |
| `sitemap: false` | 검색엔진 sitemap에서 제외 |

메인 순서는 `_config.yml`의 `main_order` 목록 (작품 slug를 원하는 순서로). 목록에 없는 작품은 맨 앞에 최근 추가한 것부터 나온다.
메인은 한 줄에 놓인 작품들의 높이가 같아지는 배치라, 비율이 비슷한 작품끼리 이어지게 두면 더 보기 좋다.

작품 페이지에 보일 스틸은 파일 이름 순서로 앞에서부터 6장. 보여줄 사진을 01~06으로, 나머지는 뒤 번호나 `_`로.

## 그 밖의 파일

- 이름 아래 역할, 하단 문구, 필터 카테고리, Worked with 목록, 연락처: `_config.yml`
- About 페이지 글: `about.html`
- 디자인: `style/*.css`
- 공통 HTML (head, header, footer, 영상 embed): `_includes/`
- 작품 페이지 틀: `_layouts/work.html`

## 로컬에서 미리보기 (선택)

```
gem install bundler jekyll jekyll-sitemap
jekyll serve
```

→ http://localhost:4000

## 검색 노출 (SEO)

- 제목·설명·구조화 데이터(JSON-LD)는 작품 파일과 `_config.yml`에서 자동으로 만들어진다 (`_includes/head.html`, `_includes/schema.html`).
- `/llms.txt`(AI 검색용 요약)와 `/sitemap.xml`(스틸 사진 포함)도 자동. 숨긴 작품은 둘 다에서 빠지고 `noindex`가 붙는다.
- `_config.yml`의 `same_as`에 YouTube·Vimeo 등 다른 프로필 주소를 넣으면 검색엔진이 같은 사람으로 묶는다.
- 구글·네이버·빙 소유 확인 코드는 `google_site_verification` / `naver_site_verification` / `bing_site_verification`에 넣는다.
