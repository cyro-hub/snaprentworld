import {
  S3Client,
  GetObjectCommand,
  PutObjectCommand,
} from "@aws-sdk/client-s3";
import ffmpeg from "fluent-ffmpeg";
import ffmpegPathRaw from "ffmpeg-static";
const ffmpegPath: string = ffmpegPathRaw ?? "";
import axios from "axios";
import fs from "fs";
import path from "path";
import stream from "stream";
import { promisify } from "util";

import dotenv from "dotenv";
dotenv.config();

const pipeline = promisify(stream.pipeline);

const s3 = new S3Client({
  region: "auto",
  endpoint: process.env.R2_ENDPOINT,
  credentials: {
    accessKeyId: process.env.R2_ACCESS_KEY_ID!,
    secretAccessKey: process.env.R2_SECRET_ACCESS_KEY!,
  },
});

interface VideoJob {
  key: string;
  propertyId: string;
  token?: string;
}

async function getObjectBuffer(bucket: string, key: string): Promise<Buffer> {
  const { Body } = await s3.send(
    new GetObjectCommand({ Bucket: bucket, Key: key })
  );

  if (Body instanceof Uint8Array) return Buffer.from(Body);

  const chunks: Uint8Array[] = [];
  await pipeline(
    Body as NodeJS.ReadableStream,
    new stream.Writable({
      write(chunk, _encoding, callback) {
        chunks.push(chunk);
        callback();
      },
    })
  );

  return Buffer.concat(chunks);
}

export async function compressVideoJob(job: VideoJob) {
  try {
    const tmpPath = `/tmp/${path.basename(job.key)}`;
    const compressedPath = `/tmp/compressed-${path.basename(job.key)}`;

    const buffer = await getObjectBuffer(process.env.R2_BUCKET!, job.key);
    fs.writeFileSync(tmpPath, buffer);

    await new Promise<void>((resolve, reject) => {
      ffmpeg(tmpPath)
        .setFfmpegPath(ffmpegPath)
        .outputOptions("-vf scale=720:-2", "-b:v 1M", "-c:a aac")
        .save(compressedPath)
        .on("end", () => resolve())
        .on("error", reject);
    });

    const compressedBuffer = fs.readFileSync(compressedPath);
    const compressedKey = job.key.replace(/(\.\w+)$/, "-compressed$1");

    await s3.send(
      new PutObjectCommand({
        Bucket: process.env.R2_BUCKET!,
        Key: compressedKey,
        Body: compressedBuffer,
        ContentType: "video/mp4",
      })
    );

    await axios.post(
      `${process.env.BACKEND_URL}/property-files/compressed`,
      {
        propertyId: job.propertyId,
        fileUrl: `https://pub-${process.env.ACCOUNT_ID}.r2.dev/${compressedKey}`,
      },
      {
        headers: job.token
          ? { Authorization: `Bearer ${job.token}` }
          : undefined,
      }
    );

    fs.unlinkSync(tmpPath);
    fs.unlinkSync(compressedPath);

    console.log(`✅ Compressed video uploaded: ${compressedKey}`);
  } catch (err) {
    console.error("❌ Video compression failed:", err);
  }
}
