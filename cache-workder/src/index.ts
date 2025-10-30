export default {
	async fetch(request: Request, env: any, ctx: ExecutionContext): Promise<Response> {
		const url = new URL(request.url);
		const cache = caches.default;

		const keyParams = new URLSearchParams(url.searchParams);
		keyParams.delete('userId');
		keyParams.delete('ip');
		const cacheKey = new Request(url.origin + url.pathname + '?' + keyParams.toString(), request);

		let cachedResponse = await cache.match(cacheKey);
		if (cachedResponse) {
			console.log('⚡ Cache hit:', keyParams.toString());
			return cachedResponse;
		}

		console.log('🌀 Cache miss:', keyParams.toString());

		const backendUrl = `${env.RENDER_API_URL}?${url.searchParams.toString()}`;
		const backendResponse = await fetch(backendUrl, {
			method: 'GET',
			headers: { 'Content-Type': 'application/json' },
		});

		if (backendResponse.ok) {
			const responseToCache = new Response(backendResponse.body, {
				headers: {
					'Content-Type': 'application/json',
					'Cache-Control': 'public, max-age=3600',
				},
			});

			ctx.waitUntil(cache.put(cacheKey, responseToCache.clone()));
			return responseToCache;
		}

		return backendResponse;
	},
};
