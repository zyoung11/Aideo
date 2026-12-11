package main

import "core:os"
import aideo "../.."

// ci_trans dumps one synthetic avatar frame so the emitted sixel can
// be decoded and checked for transparent ground.
main :: proc() {
	w, h := 120, 60
	rgba := make([]u8, w * h * 4)
	for y in 20 ..< 30 {
		for x in 20 ..< 30 {
			o := (y * w + x) * 4
			rgba[o] = 255
			rgba[o + 3] = 255
		}
	}
	pool: aideo.StripPool
	aideo.strip_pool_init(&pool, 4)
	defer aideo.strip_pool_stop(&pool)
	cache: aideo.StripCache
	aideo.strip_cache_init(&cache, (h + 5) / 6)
	out: aideo.Buffer
	aideo.buffer_init(&out, 1 << 16)
	pal := aideo.get_palette(64)
	aideo.sixel_encode(&pool, &out, rgba, w, h, pal, &cache)
	_ = os.write_entire_file("/tmp/avatar.sixel", out.buf[:out.pos])
}
