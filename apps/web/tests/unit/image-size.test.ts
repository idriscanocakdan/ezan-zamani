import { describe, expect, it } from "vitest";
import { readImageInfo } from "@/lib/image-size";

function png(width: number, height: number) {
  const b = new Uint8Array(33);
  b.set([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0, 0, 0, 13, 0x49, 0x48, 0x44, 0x52]);
  const v = new DataView(b.buffer);
  v.setUint32(16, width);
  v.setUint32(20, height);
  return b;
}

function jpeg(width: number, height: number) {
  // SOI, APP0 (length 16), SOF0 (length 17)
  const app0 = [0xff, 0xe0, 0x00, 0x10, ...new Array(14).fill(0)];
  const sof0 = [0xff, 0xc0, 0x00, 0x11, 0x08, height >> 8, height & 255, width >> 8, width & 255, 3, ...new Array(9).fill(0)];
  return new Uint8Array([0xff, 0xd8, ...app0, ...sof0]);
}

describe("readImageInfo", () => {
  it("reads PNG dimensions from IHDR", () => {
    expect(readImageInfo(png(1024, 1024))).toEqual({ type: "image/png", width: 1024, height: 1024 });
  });
  it("reads JPEG dimensions from the SOF segment after other segments", () => {
    expect(readImageInfo(jpeg(1290, 2796))).toEqual({ type: "image/jpeg", width: 1290, height: 2796 });
  });
  it("rejects non-images and truncated files", () => {
    expect(readImageInfo(new TextEncoder().encode("<svg xmlns='http://www.w3.org/2000/svg'/>"))).toBeNull();
    expect(readImageInfo(png(1024, 1024).slice(0, 20))).toBeNull();
    expect(readImageInfo(png(0, 10))).toBeNull();
    expect(readImageInfo(new Uint8Array([0xff, 0xd8, 0xff]))).toBeNull();
  });
  it("does not trust a PNG-looking signature without IHDR", () => {
    const fake = png(10, 10);
    fake[12] = 0x41;
    expect(readImageInfo(fake)).toBeNull();
  });
});
