import { useEffect, useState } from 'react';

type Status = 'yes' | 'limited' | 'hackable' | 'no' | 'unknown' | 'error';

interface Result {
	status: Status;
	source?: string;
	url?: string;
	notes?: string;
}

/** The parts of Steam's app overview used here. */
export interface App {
	appid: number;
	display_name: string;
	BIsModOrShortcut?: () => boolean;
}

const LABELS: Record<Status, { text: string; description: string }> = {
	yes: { text: 'HDR', description: 'This game has an HDR mode' },
	limited: { text: 'HDR (limited)', description: 'This game has a limited HDR mode' },
	hackable: { text: 'HDR (mod)', description: 'HDR needs a mod or a workaround' },
	no: { text: 'No HDR', description: 'This game has no HDR mode' },
	unknown: { text: 'HDR unknown', description: 'Nobody has recorded whether this game has an HDR mode' },
	error: { text: 'HDR ?', description: 'The HDR lookup failed. Reopen this page to try again' },
};

// Matches Steam's collection labels, which it sits next to.
const CSS = `
.hdrb-badge {
	margin-inline-start: 6px;
	margin-bottom: 4px;
	padding: 0 6px;
	border: 1px solid #ffffff1a;
	font-size: 12px;
	text-align: center;
	text-transform: uppercase;
	white-space: nowrap;
	color: #fff9;
	background-color: #0000001a;
	backdrop-filter: blur(6px);
	transition: filter 0.16s ease-in-out;
}
.hdrb-badge[data-url] { cursor: pointer; }
.hdrb-badge[data-url]:hover { filter: brightness(1.35); }
.hdrb-yes { font-weight: 700; color: #ffd35c; border-color: #ffd35c80; background-color: #000000b3; }
.hdrb-limited { color: #ffb37a; border-color: #ffb37a66; background-color: #000000b3; }
.hdrb-hackable { color: #d3b5ff; border-color: #d3b5ff66; background-color: #000000b3; }
`;

const results = new Map<number, Promise<Result>>();

function lookup(app: App): Promise<Result> {
	let result = results.get(app.appid);
	if (!result) {
		// shortcuts have ids with the top bit set
		const isSteam = app.appid < 0x80000000 && !app.BIsModOrShortcut?.();
		result = backend
			.hdrLookup(app.appid, app.display_name ?? '', isSteam)
			// Millennium decodes JSON strings itself, but its typings say string
			.then((raw: unknown) => (typeof raw === 'string' ? JSON.parse(raw) : raw) as Result)
			.catch((e: unknown): Result => {
				console.error('HDR lookup failed', e);
				return { status: 'error' };
			})
			.then((r: Result) => {
				if (r.status === 'error') results.delete(app.appid);
				return r;
			});
		results.set(app.appid, result);
	}
	return result;
}

export const HdrBadge = ({ app }: { app: App }) => {
	const [result, setResult] = useState<Result>();

	useEffect(() => {
		let current = true;
		lookup(app).then((r) => current && setResult(r));
		return () => {
			current = false;
		};
	}, [app.appid]);

	if (!result) return null;
	const { text, description } = LABELS[result.status] ?? LABELS.unknown;
	const { url, source, notes } = result;
	const tooltip = [description, notes, source && `Source: ${source}`].filter(Boolean).join('\n\n');

	return (
		<>
			<style>{CSS}</style>
			<div
				className={`hdrb-badge hdrb-${result.status}`}
				title={tooltip}
				data-url={url}
				onClick={() => url && SteamClient.System.OpenInSystemBrowser(url)}
			>
				{text}
			</div>
		</>
	);
};
