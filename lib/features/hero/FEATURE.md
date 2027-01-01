# hero

Opening screen: looping lobby video (`assets/videos/hero.mp4`, muted, poster `hero_poster.jpg`), name, one line, two buttons.
No state of its own. Buttons send intents to `ShellCubit` (go to works) and `ContactCubit` (open WhatsApp).
Video loads through `core/widgets/loop_video.dart`, which shows the poster first and stays still when the device asks for reduced motion.

## Theme

- The hero home section inherits the base static marble background and Alexandria typography without changing its layout or copy.
