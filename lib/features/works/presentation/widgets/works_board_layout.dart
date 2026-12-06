class WorkBoardPosition {
  const WorkBoardPosition(this.left, this.top, this.rotation);

  final double left;
  final double top;
  final double rotation;
}

const desktopWorkBoardLayout = <WorkBoardPosition>[
  WorkBoardPosition(.03, .04, -7),
  WorkBoardPosition(.23, .09, 5),
  WorkBoardPosition(.43, .03, -4),
  WorkBoardPosition(.63, .10, 7),
  WorkBoardPosition(.82, .04, -6),
  WorkBoardPosition(.08, .34, 4),
  WorkBoardPosition(.30, .38, -8),
  WorkBoardPosition(.52, .33, 5),
  WorkBoardPosition(.73, .40, -5),
  WorkBoardPosition(.04, .66, -4),
  WorkBoardPosition(.26, .70, 7),
  WorkBoardPosition(.48, .66, -6),
  WorkBoardPosition(.69, .70, 5),
  WorkBoardPosition(.86, .62, -8),
  WorkBoardPosition(.14, .85, 3),
  WorkBoardPosition(.84, .86, -4),
];

const compactMobileWorkBoardLayout = <WorkBoardPosition>[
  WorkBoardPosition(.03, .03, -4),
  WorkBoardPosition(.55, .03, 4),
  WorkBoardPosition(.07, .24, 3),
  WorkBoardPosition(.53, .24, -4),
  WorkBoardPosition(.03, .45, -3),
  WorkBoardPosition(.55, .45, 4),
  WorkBoardPosition(.08, .66, 4),
  WorkBoardPosition(.53, .66, -3),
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
