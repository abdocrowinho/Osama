class WorkBoardPosition {
  const WorkBoardPosition(this.left, this.top, this.rotation);

  final double left;
  final double top;
  final double rotation;
}

// Four rows leave a clear title band across the top of the zoomed board.
const desktopWorkBoardLayout = <WorkBoardPosition>[
  WorkBoardPosition(.04, .22, -7),
  WorkBoardPosition(.28, .22, 5),
  WorkBoardPosition(.52, .22, -4),
  WorkBoardPosition(.76, .22, 7),
  WorkBoardPosition(.04, .41, -6),
  WorkBoardPosition(.28, .41, 4),
  WorkBoardPosition(.52, .41, -8),
  WorkBoardPosition(.76, .41, 5),
  WorkBoardPosition(.04, .60, -5),
  WorkBoardPosition(.28, .60, 7),
  WorkBoardPosition(.52, .60, -4),
  WorkBoardPosition(.76, .60, 6),
  WorkBoardPosition(.04, .79, -4),
  WorkBoardPosition(.28, .79, 5),
  WorkBoardPosition(.52, .79, -6),
  WorkBoardPosition(.76, .79, 4),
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
