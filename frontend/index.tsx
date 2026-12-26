import { definePlugin, Field } from 'millennium';
import { HdrBadge, type App } from './HdrBadge';

/**
 * Called by the patch in backend/main.lua, in the row of collection names.
 * The key gives every game a fresh badge.
 * @ffi
 */
export const hdrBadge = {
	render: (app?: App) => app && <HdrBadge key={`hdr-${app.appid}`} app={app} />,
};

const Icon = () => (
	<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round">
		<circle cx="12" cy="12" r="4" />
		<path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M19 5l-2 2M7 17l-2 2" />
	</svg>
);

export default definePlugin(() => ({
	title: 'HDR Badges',
	icon: <Icon />,
	content: (
		<Field
			label="HDR Badges"
			description="The badge is on each game's library page, next to its collections. Click it to open its source. Data: PCGamingWiki and the Steam store."
		/>
	),
}));
