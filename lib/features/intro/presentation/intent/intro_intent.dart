sealed class IntroIntent { const IntroIntent(); }
class IntroNext extends IntroIntent { const IntroNext(); }
class IntroPrevious extends IntroIntent { const IntroPrevious(); }
class IntroAnimationFinished extends IntroIntent { const IntroAnimationFinished(); }
class IntroReleaseFinished extends IntroIntent { const IntroReleaseFinished(); }
class IntroReenter extends IntroIntent { const IntroReenter(this.offset); final double offset; }
class IntroReenterHome extends IntroIntent { const IntroReenterHome(); }

class IntroForceReleased extends IntroIntent { const IntroForceReleased(); }
