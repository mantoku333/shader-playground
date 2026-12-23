# Shader Playground

Shadertoy の Image パスで動く GLSL のスケッチ集。数値を変えて、光や動きがどう変わるか試せます。

| [Umbral Tide](shaders/umbral-tide.glsl) | [Last Train](shaders/last-train.glsl) |
| --- | --- |
| [![青と金の二重らせん](previews/umbral-tide.png)](shaders/umbral-tide.glsl) | [![夜の車窓から見える街並み](previews/last-train.png)](shaders/last-train.glsl) |
| `TWIST` の符号を逆にして、渦の巻き方を見比べる。 | `PARALLAX` を 0 にして、街と架線の速度をそろえる。 |

## ローカルで試す

Node.js 18 以上と WebGL 2 対応ブラウザを使います。外部パッケージのインストールは不要です。

```sh
npm run dev
```

[作品一覧](http://127.0.0.1:5173/) から作品を開き、`shaders/` の GLSL を編集して保存するとページが再読み込みされます。停止はターミナルで Ctrl+C。

スライダーの調整はブラウザ内だけで有効です。残したい場合は「GLSLをコピー」でソースを保存してください。Umbral Tide では「コードを見る」からファイルも保存できます。

## 新しいスケッチを追加する

`shaders/ripple.glsl` など、英小文字・数字・ハイフン・アンダースコアを使った名前でファイルを作成すると、一覧に追加されます。例えば以下は、中心から波紋が広がる最小例です。

```glsl
void mainImage(out vec4 color, in vec2 pixel) {
    vec2 p = (pixel - 0.5 * iResolution.xy) / iResolution.y;
    float ring = 0.5 + 0.5 * cos(60.0 * length(p) - 4.0 * iTime);
    color = vec4(vec3(0.1, 0.5, 1.0) * ring, 1.0);
}
```

- 標準ビューアは `iResolution`、`iTime`、`iMouse` に対応。テクスチャや Buffer パスは未対応です。
- サムネイルは任意。例では `previews/ripple.png` を置きます。
- 専用の操作パネルを作る場合は `viewer/default.html` を `viewer/ripple.html` にコピーし、`__SOURCE__` を残して編集します。

## 書き出し

`npm run build` で `dist/index.html` と作品別の単体 HTML を生成します。オフラインでも開けます。`npm test` はビルド後に作品リンク、GLSL の埋め込み、ビューアの JavaScript 構文を検査します。

## クレジット

**Umbral Tide** は [メタグルスル「261223 C (渦潮) [313]」](https://www.shadertoy.com/view/sfffzl) を基に、曲がる中心軸、二重らせん、発光と色調整を加えた改変作品です。原作の参照元は [XorDev](https://x.com/XorDev/status/2135570031555514519)。この改変作品には [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) を適用しています。
