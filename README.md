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
artist: "아티스트"          # 없으면 줄 삭제 → "by ..." 안 붙음
year: 2026
type: Music Video
role: Director, D.P., Editor
videos:
  - https://youtu.be/XXXXXXXXXXX   # 유튜브/비메오 주소 그대로 붙여넣기. 여러 개 가능
order: 1                     # 메인 그리드 순서 (작을수록 앞)
---
작품 설명은 여기에 그냥 글로 쓴다. 없으면 비워둬도 됨.
```

**4. 커밋 & 푸시** — 끝. 메인 그리드, 작품 페이지, 공유 미리보기(OG), sitemap 전부 자동.

## 선택 항목

| 항목 | 설명 |
| --- | --- |
| `short_title: "PC CAFE"` | 메인 그리드에 마우스 올렸을 때 보이는 제목을 따로 지정. 줄바꿈은 `<br />` |
| `aspect: "4:3"` | 영상 비율이 16:9가 아닐 때 |
| `hidden: true` | 메인 그리드에서 숨김 (페이지 주소는 살아있음) |
| `sitemap: false` | 검색엔진 sitemap에서 제외 |

순서를 바꾸려면 각 작품 파일의 `order` 숫자만 바꾸면 된다.

## 그 밖의 파일

- 이메일·전화·인스타그램, 사이트 설명: `_config.yml`
- About 페이지 글: `about.html`
- 디자인: `style/*.css`
- 공통 HTML (head, footer, 영상 embed): `_includes/`
- 작품 페이지 틀: `_layouts/work.html`

## 로컬에서 미리보기 (선택)

```
gem install bundler jekyll jekyll-sitemap
jekyll serve
```

→ http://localhost:4000
