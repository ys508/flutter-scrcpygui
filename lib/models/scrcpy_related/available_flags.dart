List<String> availableFlags = [
  //mode
  'scrcpy',
  '-s ',
  '--no-video',
  '--no-audio',
  //video
  '--display-id=',
  '--video-codec=',
  '--video-encoder=',
  '--video-bit-rate=',
  '-b ',
  '--max-fps=',
  '--max-size=',
  '-m ',
  //audio
  '--audio-source=',
  '--audio-dup',
  '--audio-codec=',
  '--audio-encoder=',
  '--audio-bit-rate=',
  //device
  '--stay-awake',
  '-w ',
  '--turn-screen-off',
  '-S',
  '-Sw',
  '-wS',
  '--show-touches',
  '-t',
  '--power-off-on-close',
  //window
  '--no-window',
  '--window-title=',
  '--window-borderless',
  '--always-on-top',
  '--disable-screensaver',
  '--time-limit=',
  //info
  '--list-displays',
  '--list-encoders',
  '--list-cameras',
  '--list-camera-sizes',
  '--list-apps',
  //scrcpy >= 4.0
  '--flex-display',
  '-x',
  '--keep-active',
  '--background-color=',
  '--no-window-aspect-ratio-lock',
  '--render-fit=',
  '--min-size-alignment=',
  '--camera-torch',
  '--camera-zoom=',
  //scrcpy >= 4.1
  '--ignore-video-encoder-constraints',
  '--no-terminal-title',
  //scrcpy >= 5.0
  '--hwdec=',
  //scrcpy >= 5.1
  '--vd-name=',
  //scrcpy >= 5.2
  '--vd-desktop-mode',
];
