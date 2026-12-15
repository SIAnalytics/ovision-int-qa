from pathlib import Path

import pytest


def pytest_addoption(parser):
    parser.addoption(
        "--chromium-version",
        choices=("108", "129", "both"),
        default="both",
        help="실행할 Chromium 버전 (기본값은 두 버전 모두)",
    )


def pytest_generate_tests(metafunc):
    # 브라우저가 필요한 테스트만 두 버전으로 실행한다.
    if "chromium_version" in metafunc.fixturenames:
        selected = metafunc.config.getoption("--chromium-version")
        versions = ["108", "129"] if selected == "both" else [selected]
        metafunc.parametrize("chromium_version", versions, scope="session")


@pytest.fixture(scope="session")
def browser_type_launch_args(browser_type_launch_args, chromium_version, browser_name):
    if browser_name != "chromium" or "channel" in browser_type_launch_args:
        raise pytest.UsageError("버전별 검증에는 기본 Chromium 브라우저를 사용하세요.")

    options = {"headless": True, **browser_type_launch_args}
    if chromium_version == "108":
        executable = Path(__file__).parent / ".browsers" / "chromium-108"
        if not executable.is_file():
            raise pytest.UsageError("bash scripts/install_chromium_108.sh를 먼저 실행하세요.")
        options["executable_path"] = str(executable.resolve())
    return options


@pytest.fixture(scope="session")
def browser(browser, chromium_version):
    # 제품 테스트가 잘못된 브라우저 버전으로 통과하는 것을 막는다.
    assert browser.version.split(".")[0] == chromium_version, (
        f"요청한 Chromium {chromium_version}, 실제 실행 버전 {browser.version}"
    )
    return browser
