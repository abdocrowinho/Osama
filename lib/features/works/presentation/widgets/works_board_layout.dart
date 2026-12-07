class WorkBoardPosition {
  const WorkBoardPosition(this.left, this.top, this.rotation);

  final double left;
  final double top;
  final double rotation;
}

// Keep the title band clear; the first row starts below 12% of the wall.
const desktopWorkBoardLayout = <WorkBoardPosition>[
  WorkBoardPosition(.04, .24, -7),
  WorkBoardPosition(.28, .24, 5),
  WorkBoardPosition(.52, .24, -4),
  WorkBoardPosition(.76, .24, 7),
  WorkBoardPosition(.04, .43, -6),
  WorkBoardPosition(.28, .43, 4),
  WorkBoardPosition(.52, .43, -8),
  WorkBoardPosition(.76, .43, 5),
  WorkBoardPosition(.04, .62, -5),
  WorkBoardPosition(.28, .62, 7),
  WorkBoardPosition(.52, .62, -4),
  WorkBoardPosition(.76, .62, 6),
  WorkBoardPosition(.04, .80, -4),
  WorkBoardPosition(.28, .80, 5),
  WorkBoardPosition(.52, .80, -6),
  WorkBoardPosition(.76, .80, 4),
];

const compactMobileWorkBoardLayout = <WorkBoardPosition>[
  WorkBoardPosition(.04, .22, -4),
  WorkBoardPosition(.53, .22, 4),
  WorkBoardPosition(.04, .41, 3),
  WorkBoardPosition(.53, .41, -4),
  WorkBoardPosition(.04, .60, -3),
  WorkBoardPosition(.53, .60, 4),
  WorkBoardPosition(.04, .79, 4),
  WorkBoardPosition(.53, .79, -3),
];

const expandedMobileWorkBoardLayout = <WorkBoardPosition>[
  WorkBoardPosition(.03, .02, -4),
  WorkBoardPosition(.55, .02, 4),
  WorkBoardPosition(.07, .14, 3),
  WorkBoardPosition(.53, .14, -4),
  WorkBoardPosition(.03, .26, -3),
  WorkBoardPosition(.55, .26, 4),
  WorkBoardPosition(.08, .38, 4),
  WorkBoardPosition(.53, .38, -3),
  WorkBoardPosition(.03, .50, -4),
  WorkBoardPosition(.55, .50, 3),
  WorkBoardPosition(.07, .62, 4),
  WorkBoardPosition(.53, .62, -4),
  WorkBoardPosition(.03, .74, -3),
  WorkBoardPosition(.55, .74, 4),
  WorkBoardPosition(.08, .86, 3),
  WorkBoardPosition(.53, .86, -4),
];
