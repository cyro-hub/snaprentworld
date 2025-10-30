var index_default = {
	async fetch(
		request: { headers: { get: (arg0: string) => any }; url: string | URL; formData: () => any },
		env: {
			BACKEND_URL: string;
			MY_BUCKET: R2Bucket;
			ACCOUNT_ID: string;
			R2_BUCKET_NAME_VAR: string;
		}
	) {
		try {
			const authHeader = request.headers.get('Authorization');
			if (!authHeader?.startsWith('Bearer ')) return new Response('Unauthorized', { status: 401 });

			const token = authHeader.split(' ')[1];
			const propertyId = new URL(request.url).searchParams.get('propertyId');
			if (!propertyId) return new Response('propertyId is required', { status: 400 });

			const verify = await fetch(`${env.BACKEND_URL}/auth/verify-token`, {
				method: 'POST',
				headers: { Authorization: `Bearer ${token}` },
			});
			if (!verify.ok) return new Response('Invalid token', { status: 401 });

			const formData = await request.formData();
			const files = formData.getAll('files');
			if (!files.length) return new Response('No files uploaded', { status: 400 });

			for (const file of files) {
				if (!file.type.startsWith('image/') && !file.type.startsWith('video/')) {
					return new Response(`Invalid file type: ${file.name}. Only images and videos are allowed.`, { status: 400 });
				}
			}

			const uploadedFiles = [];

			for (const file of files) {
				const typeFolder = file.type.startsWith('image') ? 'images' : 'videos';
				const key = `${typeFolder}/property/${Date.now()}-${crypto.randomUUID()}-${file.name}`;

				await env.MY_BUCKET.put(key, file, {
					httpMetadata: { contentType: file.type },
				});

				uploadedFiles.push({
					url: `https://pub-${env.ACCOUNT_ID}.r2.dev/${key}`,
					type: typeFolder,
				});
			}

			await fetch(`${env.BACKEND_URL}/properties/property-files`, {
				method: 'POST',
				headers: {
					'Content-Type': 'application/json',
					Authorization: `Bearer ${token}`,
				},
				body: JSON.stringify({ propertyId, files: uploadedFiles }),
			});

			return Response.json({ success: true, files: uploadedFiles });
		} catch (err) {
			console.error(err);
			return new Response('Worker error', { status: 500 });
		}
	},
};

export { index_default as default };
