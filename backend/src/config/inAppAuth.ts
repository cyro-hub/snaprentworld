import { google } from "googleapis";

export async function getGoogleAccessToken() {
  const auth = new google.auth.GoogleAuth({
    keyFile: process.env.GOOGLE_SERVICE_ACCOUNT_KEY_PATH,
    scopes: ["https://www.googleapis.com/auth/androidpublisher"],
  });

  const token = await auth.getAccessToken();
  return token;
}
