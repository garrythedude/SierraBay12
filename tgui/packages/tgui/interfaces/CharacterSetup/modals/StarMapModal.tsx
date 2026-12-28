import { useEffect, useRef, useState } from 'react';

import { useBackend } from '../../../backend';
import { CsButton } from '../components/Common';
import type { CharacterSetupData } from '../types';
import { OverlayModal } from './OverlayModal';

/** How long the files and the page may take before the player is offered another try */
const LOAD_TIMEOUT = 20000;

/** What the page sends: see "Game package" in the README of garrythedude/sierra-galaxy-map */
type StarMapMessage = {
  ready?: true;
  set_homeworld?: string;
  open_wiki?: string;
};

/**
 * The galactic map. It is a page of its own (mods/starmap_background/map), made in another repository, so it runs in a
 * sandboxed frame: it cannot reach this window or BYOND, only exchange messages. Closing the modal removes the frame,
 * and with it the map's WebGL context.
 */
export const StarMapModal = (props: { onClose: () => void }) => {
  const { act, data } = useBackend<CharacterSetupData>();
  const { onClose } = props;
  const { starmap } = data;

  const frameRef = useRef<HTMLIFrameElement | null>(null);
  const [attempt, setAttempt] = useState(0);
  const [ready, setReady] = useState(false);
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    act('open_starmap', attempt ? { again: 1 } : {});
  }, [attempt]);

  useEffect(() => {
    if (ready) return;
    const timer = setTimeout(() => setFailed(true), LOAD_TIMEOUT);
    return () => clearTimeout(timer);
  }, [attempt, ready]);

  useEffect(() => {
    const onMessage = (e: MessageEvent) => {
      const frame = frameRef.current?.contentWindow;
      if (!frame || e.source !== frame) return;
      const message: StarMapMessage | undefined = e.data?.starmap;
      if (!message) return;
      if (message.ready) {
        setReady(true);
        setFailed(false);
      } else if (typeof message.set_homeworld === 'string') {
        act('set_homeworld', { homeworld: message.set_homeworld });
      } else if (typeof message.open_wiki === 'string') {
        act('open_wiki', { url: message.open_wiki });
      }
    };
    window.addEventListener('message', onMessage);
    return () => window.removeEventListener('message', onMessage);
  }, []);

  // Every update of the character goes to the map, also one that refuses its choice
  useEffect(() => {
    if (!ready || !starmap) return;
    const { available, current } = starmap;
    frameRef.current?.contentWindow?.postMessage(
      { starmap: { available, current } },
      '*',
    );
  }, [ready, starmap]);

  return (
    <OverlayModal
      title="Star Map"
      width="97%"
      height="94%"
      flush
      onClose={onClose}
    >
      <div className="CsStarMap">
        {starmap?.url && !failed ? (
          <iframe
            key={attempt}
            ref={frameRef}
            className="CsStarMap__frame"
            title="Star Map"
            src={starmap.url}
            sandbox="allow-scripts allow-forms"
          />
        ) : null}
        {failed ? (
          <div className="CsStarMap__note">
            <div>
              The map did not load. You can choose the homeworld from the list
              on the Background tab.
            </div>
            <CsButton
              variant="blue"
              onClick={() => {
                setFailed(false);
                setAttempt(attempt + 1);
              }}
            >
              Try again
            </CsButton>
          </div>
        ) : null}
        {!ready && !failed && !starmap?.url ? (
          <div className="CsStarMap__note">Loading the map...</div>
        ) : null}
      </div>
    </OverlayModal>
  );
};
