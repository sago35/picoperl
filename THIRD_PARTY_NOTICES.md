# 他のプロジェクトから取り込んだもの

picoperl のために書いたファイルは MIT ライセンスです ([LICENSE](LICENSE))。
次のファイルは他のプロジェクトから取り込んだもので、それぞれ元のライセンスに従います。

Perl 5 から持ってきたコードは、今のところ含んでいません (標準モジュールの代用品 `lib/*.pm` は、
本家と同じ API を一から書き直したものです)。今後 Perl 5 のコードを取り込む場合は、
Perl 5 と同じ条件 (Artistic License または GPL) に従い、ここに書き足します。

## リポジトリに含むもの

| ファイル | 出どころ | ライセンス |
|---|---|---|
| `firmware/fatfs/` | FatFs R0.15a (ChaN) | FatFs ライセンス (BSD 1 条項相当)。`firmware/fatfs/LICENSE.txt` |
| `firmware/pico_sdk_import.cmake` | Raspberry Pi Pico SDK | BSD-3-Clause |
| `src/fonts/glcdfont.c` | Adafruit GFX Library の 5x7 フォント | BSD (Adafruit Industries) |
| `src/fonts/FreeMonoBold9pt7b.h` | GNU FreeFont (FreeMono Bold) を Adafruit GFX 形式にしたもの | GPLv3 以降 (フォント例外つき) |
| `src/fonts/shnmk12.go` | 東雲フォント 12px (The Electronic Font Open Laboratory) を tinyfont の形式にしたもの | パブリックドメイン相当。`src/fonts/shnm-LICENSE` |
| `src/fonts/gophers32pt.go`, `src/fonts/gophers58pt.go` | tinyfont の gophers フォント (作者 Jaana B Dogan) | **CC BY-NC 4.0 (営利利用不可)**。`src/fonts/gophers-LICENSE.txt` |

`workshop/` の例は、[tinygo-keeb/workshop](https://github.com/tinygo-keeb/workshop) の Go の例を Perl に移植したものです。
picoperl の他のファイルと同じく MIT ライセンス ([LICENSE](LICENSE)) で公開します。

`src/pp_fonts.c` は、上のフォントを `tools/gfxfont.pl` で C の表にしたもので、各フォントのデータは
元のライセンスに従います。フォントの変換には tinyfont (tinygo-org/tinyfont、BSD-3-Clause) の形式と
ツールの出力を使っています。

### gophers フォントについて

gophers フォントは CC BY-NC 4.0 (営利利用不可) のため、**既定のビルドには入れていません**。
`cmake -DPICOPERL_FONT_GOPHERS=ON` (または `make uf2 ... GOPHERS=1`) でビルドしたときだけ入ります。
gophers フォントを入れたファームウェアは、全体として営利目的には使えません。

## ファームウェア (uf2) に組み込まれるもの

ファームウェアのビルドでは、リポジトリの外にある次のライブラリを組み込みます。
uf2 を配布するときは、これらの著作権表示とライセンスも添えてください。

| ライブラリ | ライセンス |
|---|---|
| Raspberry Pi Pico SDK (Copyright (c) 2020 Raspberry Pi (Trading) Ltd.) | BSD-3-Clause |
| TinyUSB (Copyright (c) 2018, hathach (tinyusb.org)) | MIT |
| FatFs (Copyright (C) 2024, ChaN) | FatFs ライセンス (上記) |

ブラウザ版 (`wasm/`) は emscripten でビルドし、emscripten のランタイム (MIT / University of Illinois/NCSA) を含みます。
