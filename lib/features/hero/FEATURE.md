# hero

Opening screen: a framed picture beside the copy, showing a marble block that splits open as the page scrolls (`assets/videos/hero_vid.mp4`, poster `hero_vid_poster.jpg`).
The section is 340% of the viewport tall. The picture stays pinned while the scroll offset (from `ScrollOffsetScope`) picks the video time; the video is only sought, never played.
Encode a replacement with short keyframe spacing (`-g 4 -bf 0`) so seeking stays smooth.
With reduced motion the scroll still drives the video, without smoothing.
No state in a cubit. The button sends an intent to `ContactCubit` (open WhatsApp); the secondary link asks `ShellCubit` for the works section.
