"""유니티 WebGL 빌드를 브라우저에서 열 수 있게 띄우는 정적 서버.

파이썬 기본 `http.server`로는 안 된다. 유니티가 산출물을 gzip(또는 brotli)으로 압축해
`light.wasm.gz` 같은 이름으로 내놓는데, 기본 서버는 `Content-Encoding` 헤더를 안 붙인다.
그러면 브라우저가 압축된 바이트를 자바스크립트로 파싱하려다 죽는다:

    SyntaxError: Invalid or unexpected token

이 서버는 `.gz`·`.br`을 만나면 알맞은 `Content-Encoding`과, 압축을 벗긴 안쪽 확장자
(`.js`·`.wasm`·`.data`)에 맞는 `Content-Type`을 붙인다.

실행:
    python tools/serve_webgl.py light
    python tools/serve_webgl.py fire --port 8081

그다음 브라우저에서 http://localhost:8080 을 연다. 같은 Wi-Fi의 다른 기기에서는
http://<PC의 IP>:8080 으로 붙는다.
"""

import argparse
import functools
import http.server
import os
import socketserver
import sys

# 압축 확장자 → HTTP 콘텐츠 인코딩 이름.
ENCODINGS = {".gz": "gzip", ".br": "br"}

# 압축 해제 폴백(PlayerSettings.WebGL.decompressionFallback)을 켜면 유니티는 산출물을
# `.unityweb`으로 내놓고 로더가 자바스크립트로 직접 푼다. 그때는 서버가 인코딩 헤더를
# 붙이지 않아도 되므로 이 표에 없어도 정상이다 — 정적 호스팅(GitHub Pages)과 같은 조건이다.

# 압축을 벗긴 안쪽 확장자 → MIME 타입. 유니티 WebGL이 내놓는 셋이다.
CONTENT_TYPES = {
    ".js": "application/javascript",
    ".wasm": "application/wasm",
    ".data": "application/octet-stream",
    ".symbols.json": "application/json",
}

DEFAULT_PORT = 8080


class WebGLHandler(http.server.SimpleHTTPRequestHandler):
    """압축된 유니티 산출물에 인코딩·타입 헤더를 붙여 주는 핸들러."""

    def end_headers(self) -> None:
        """헤더를 닫기 직전에 압축 인코딩 헤더를 끼워 넣는다."""
        encoding = ENCODINGS.get(os.path.splitext(self.translate_path(self.path))[1])

        if encoding is not None:
            self.send_header("Content-Encoding", encoding)

        super().end_headers()

    def guess_type(self, path: str) -> str:
        """
        콘텐츠 타입을 정한다. 압축 산출물은 <b>압축을 벗긴 안쪽 확장자</b>로 판단한다 —
        `light.wasm.gz`의 타입은 `application/gzip`이 아니라 `application/wasm`이어야 한다.

        헤더를 덧붙이지 않고 여기서 갈아 끼우는 이유는, 덧붙이면 `Content-Type`이 두 번
        나가고 브라우저가 앞엣것(틀린 쪽)을 집기 때문이다.
        """
        _, ext = os.path.splitext(path)

        if ext in ENCODINGS:
            inner = os.path.splitext(path[: -len(ext)])[1]

            return CONTENT_TYPES.get(inner, "application/octet-stream")

        # 파이썬 기본 매핑은 .js를 text/plain으로 주는 환경이 있다(윈도우 레지스트리 기준).
        return CONTENT_TYPES.get(ext) or super().guess_type(path)

    def log_message(self, fmt: str, *args) -> None:
        """요청 로그를 한 줄로 줄인다. 기본 형식은 타임스탬프가 길어 읽기 어렵다."""
        sys.stderr.write(f"{self.address_string()} {fmt % args}\n")


def main() -> None:
    """인자를 읽어 해당 빌드 폴더를 띄운다."""
    parser = argparse.ArgumentParser(description="유니티 WebGL 빌드를 띄운다.")
    parser.add_argument(
        "scene",
        nargs="?",
        default=os.path.join("Build", "WebGL"),
        help="빌드 폴더 이름(mainhall · fire · light · water) 또는 경로. "
             "생략하면 네 방을 함께 담은 Build/WebGL을 띄운다",
    )
    parser.add_argument("--port", type=int, default=DEFAULT_PORT, help=f"포트(기본 {DEFAULT_PORT})")
    args = parser.parse_args()

    root = args.scene if os.path.isdir(args.scene) else os.path.join("Build", "WebGL", args.scene)

    if not os.path.isfile(os.path.join(root, "index.html")):
        raise SystemExit(f"빌드가 없습니다: {root}/index.html")

    handler = functools.partial(WebGLHandler, directory=root)

    # 같은 포트를 바로 다시 쓰려면 필요하다(껐다 켤 때 TIME_WAIT로 막히는 것을 푼다).
    socketserver.TCPServer.allow_reuse_address = True

    with socketserver.TCPServer(("", args.port), handler) as httpd:
        print(f"{root} → http://localhost:{args.port} (Ctrl+C로 종료)")
        httpd.serve_forever()


if __name__ == "__main__":
    main()
