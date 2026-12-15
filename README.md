# ovision-int-qa

같은 Playwright 테스트를 Chromium 108과 129에서 순서대로 실행합니다. 기본 실행은 헤드리스입니다. `page`, `context`, `browser` 등 pytest-playwright의 브라우저 fixture를 쓰는 테스트에 두 버전이 적용됩니다. 브라우저가 필요 없는 테스트는 한 번만 실행합니다.

## 로컬 설치

macOS 또는 Linux에서 Python 3.12, Poetry 2.x, Bash, curl, unzip을 사용합니다. 저장소 루트에서 실행합니다.

```sh
poetry env use python3.12
poetry install
PLAYWRIGHT_DOWNLOAD_HOST=https://cdn.playwright.dev poetry run playwright install chromium
bash scripts/install_chromium_108.sh
```

Linux에서 브라우저용 시스템 라이브러리까지 설치하려면 위의 `install chromium`을 `install --with-deps chromium`으로 바꿉니다.

| Chromium | 실행 파일 |
| --- | --- |
| 108.0.5359.29 | [공식 빌드 1033](https://github.com/microsoft/playwright/blob/v1.28.0/packages/playwright-core/browsers.json)을 저장소의 `.browsers/`에 별도 설치 |
| 129.0.6668.29 | [Playwright 1.47.0 기본 빌드 1134](https://github.com/microsoft/playwright/blob/v1.47.0/packages/playwright-core/browsers.json) |

108은 Playwright 1.47.0의 기본 지원 조합에 포함되지 않습니다. 브라우저를 시작할 때 실제 주 버전을 검사하고, 108이 없으면 설치 안내와 함께 실패합니다. 두 브라우저 모두 신뢰할 수 있는 QA 환경에서만 사용합니다.

## 테스트 실행

```sh
poetry run pytest -v
poetry run pytest -v --chromium-version=108
poetry run pytest -v --chromium-version=129
poetry run pytest --html=reports/report.html --self-contained-html
```

제품 테스트를 추가한 뒤 위 명령을 실행합니다. 새 UI 테스트에서는 `page` fixture와 `get_by_test_id`를 사용합니다. 별도로 브라우저를 직접 실행하면 공통 버전 설정이 적용되지 않습니다.

DB 드라이버는 `psycopg2-binary`로 설치하며 `import psycopg2`로 사용합니다.

## 컨테이너와 Kubernetes CronJob

```sh
docker build -t ovision-int-qa:local .
docker run --rm --shm-size=1g ovision-int-qa:local
```

두 브라우저와 의존성은 빌드 시 설치합니다. 기본 명령은 두 버전의 테스트를 실행하고 pytest 종료 코드를 반환합니다. 한 버전만 실행하려면 이미지 이름 뒤에 `-v --chromium-version=108` 또는 `-v --chromium-version=129`를 지정합니다.

[`k8s/cronjob.yaml`](k8s/cronjob.yaml)은 `suspend: true`인 예시입니다. 배포 전 다음 항목을 확인합니다.

1. 클러스터 노드 아키텍처에 맞게 빌드한 이미지를 레지스트리에 올리고 `image`에 실제 경로와 고정 태그를 지정합니다. 비공개 저장소는 대상 네임스페이스의 이미지 가져오기 권한을 확인합니다.
2. 실행 시간 예시는 한국 시간 매일 오전 1시입니다. 일정과 대상 네임스페이스를 확정한 뒤 예약 실행이 필요할 때만 `suspend`를 해제합니다.
3. 계정·DB 인증 정보는 필요한 시점에 Kubernetes Secret으로 주입합니다. 기본 결과는 Pod 로그에 남습니다. HTML 리포트 보관 시에는 별도 저장소를 마운트하고 실행별 파일 경로를 지정합니다.

같은 CronJob의 중복 실행과 실패한 Job의 자동 재시도는 차단합니다. 두 버전이 순차적으로 실행되므로 생성한 시험 데이터와 변경한 사용자 설정은 각 테스트에서 정리합니다.
