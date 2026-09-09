const TTL = 3600;

const CORS = {
	"Access-Control-Allow-Origin": "*",
	"Access-Control-Allow-Methods": "GET",
	"Access-Control-Allow-Headers": "Content-Type",
	"Access-Control-Max-Age": "86400",
};

function json(body, status) {
	return new Response(JSON.stringify(body), {
		status,
		headers: { ...CORS, "Content-Type": "application/json" },
	});
}

export default {

	async fetch(request, env) {
		if (request.method === "OPTIONS") {
			return new Response(null, { status: 204, headers: CORS });
		}

		const upstream = await fetch(
			`https://rtc.live.cloudflare.com/v1/turn/keys/${env.TURN_KEY_ID}/credentials/generate-ice-servers`,
			{
				method: "POST",
				headers: {
					Authorization: `Bearer ${env.TURN_KEY_API_TOKEN}`,
					"Content-Type": "application/json",
				},
				body: JSON.stringify({ ttl: TTL }),
			},
		);

		const data = await upstream.json();
		const iceServers = (data.iceServers ?? [])
			.map((server) => ({
				...server,
				urls: [].concat(server.urls ?? []).filter((url) => !/:53(\?|$)/.test(url)),
			}))
			.filter((server) => server.urls.length > 0);

		return json({ iceServers }, 200);
	},
};
