import React from "react";
import { Composition } from "remotion";
import { Trailer } from "./Trailer";
import { FPS, TOTAL } from "./timeline";

export const Root: React.FC = () => (
  <Composition id="Trailer" component={Trailer} durationInFrames={TOTAL * FPS} fps={FPS} width={1920} height={1080} />
);
