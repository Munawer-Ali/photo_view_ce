# photo_view_ce

[![pub package](https://img.shields.io/pub/v/photo_view_ce.svg)](https://pub.dev/packages/photo_view_ce)

A maintained fork of [photo_view](https://pub.dev/packages/photo_view) by Renan C. Araújo and the Blue Fire team. A zoomable image/content widget for Flutter: pinch, rotate and drag images or any widget, plus a swipeable gallery. The original has not been released since April 2024 and has many open pull requests; this fork merges them and keeps the same API.

<img src="https://raw.githubusercontent.com/Munawer-Ali/photo_view_ce/main/screenshots/photo_view.png" width="360" alt="PhotoView image viewer" />

## Switching from photo_view

```yaml
dependencies:
  photo_view_ce: ^0.17.1
```

```dart
import 'package:photo_view_ce/photo_view.dart';
import 'package:photo_view_ce/photo_view_gallery.dart';
```

## What's new in this fork

- Double-tap zooms toward the tapped spot with `zoomToDoubleTapPosition: true`, like most photo apps (#425). Also on `PhotoViewGalleryPageOptions`.
- Mouse wheel zoom on web and desktop: `enableMouseWheelZoom: true` zooms around the cursor, within `minScale`/`maxScale` (#481). Also on `PhotoViewGalleryPageOptions`.
- Shows the loading builder again when the `imageProvider` changes, and keeps the old image with `gaplessPlayback: true` (#575 by @saimskywalker)
- No more `Null check operator used on a null value` in `_ImageWrapperState.build`
- No image drift while zooming and panning at the same time (#572 by @quaaantumdev)
- `disableDoubleTap` (#567 by @dyecks)
- `loadingBuilder` on `PhotoViewGalleryPageOptions` (#568), `strictScale` on the gallery (#554), gap between gallery pages (#574)
- Lower memory use for GIFs (#564 by @qiangjindong)

## Docs & API

The [API Docs](https://pub.dartlang.org/documentation/photo_view/latest/photo_view/photo_view-library.html) some detailed information about how to use PhotoView.


If you want to see it in practice, check the [example app](https://github.com/bluefireteam/photo_view/tree/master/example/lib) that explores most of Photo View's use cases or download the latest version apk on the [releases page](https://github.com/bluefireteam/photo_view/releases)
 

## (Very) Basic usage

Given a `ImageProvider imageProvider` (such as [AssetImage](https://docs.flutter.io/flutter/painting/AssetImage-class.html) or [NetworkImage](https://docs.flutter.io/flutter/painting/NetworkImage-class.html)):

```dart
@override
Widget build(BuildContext context) {
  return Container(
    child: PhotoView(
      imageProvider: AssetImage("assets/large-image.jpg"),
    )
  );
}
```

Result: 

![In action](https://user-images.githubusercontent.com/6718144/56463745-45ec0380-63b0-11e9-8e56-0dba5deabb1a.gif)


Read more about the `PhotoView` widget [here](https://pub.dartlang.org/documentation/photo_view/latest/photo_view/PhotoView-class.html).


## Gallery

To show several images and let user change between them, use `PhotoViewGallery`.

Read more about the gallery [here](https://pub.dartlang.org/documentation/photo_view/latest/photo_view_gallery/PhotoViewGallery-class.html).

```dart
import 'package:photo_view_ce/photo_view.dart';
import 'package:photo_view_ce/photo_view_gallery.dart';
// ...


@override
Widget build(BuildContext context) {
  return Container(
    child: PhotoViewGallery.builder(
      scrollPhysics: const BouncingScrollPhysics(),
      builder: (BuildContext context, int index) {
        return PhotoViewGalleryPageOptions(
          imageProvider: AssetImage(widget.galleryItems[index].image),
          initialScale: PhotoViewComputedScale.contained * 0.8,
          heroAttributes: PhotoViewHeroAttributes(tag: galleryItems[index].id),
        );
      },
      itemCount: galleryItems.length,
      loadingBuilder: (context, event) => Center(
        child: Container(
          width: 20.0,
          height: 20.0,
          child: CircularProgressIndicator(
            value: event == null
                ? 0
                : event.cumulativeBytesLoaded / event.expectedTotalBytes,
          ),
        ),
      ),
      backgroundDecoration: widget.backgroundDecoration,
      pageController: widget.pageController,
      onPageChanged: onPageChanged,
    )
  );
}
```

Gallery sample in the example app: 

![In action](https://user-images.githubusercontent.com/6718144/56463769-e93d1880-63b0-11e9-8586-55827c95b89c.gif)

See the code [here](https://github.com/bluefireteam/photo_view/blob/master/example/lib/screens/examples/gallery/gallery_example.dart).



## Usage with controllers

When you need to interact with PhotoView's internal state values, `PhotoViewController` and `PhotoViewScaleStateController` are the way to.

Controllers, when specified to PhotoView widget, enables the author(you) to listen for state updates through a `Stream` and change those values externally.

Read more about controllers [here](https://pub.dartlang.org/documentation/photo_view/latest/photo_view/PhotoView-class.html#controllers).

In the example app, we can see what can be achieved with controllers: 

![In action](https://user-images.githubusercontent.com/6718144/56464051-3328fd00-63b7-11e9-9c4d-73b04f72a81e.gif)

### More screenshots


| **Custom background, <br>small image <br>and custom alignment** | **Limited scale** | **Hero animation** |
| ------------- | ------------- | ------------- |
| ![In action](https://user-images.githubusercontent.com/6718144/56464128-ff4ed700-63b8-11e9-802e-a933b3e79ea3.gif) | ![In action](https://user-images.githubusercontent.com/6718144/56464182-23f77e80-63ba-11e9-87a9-4838ef20af7e.gif) | ![In action](https://user-images.githubusercontent.com/6718144/56464202-9700f500-63ba-11e9-9f47-14e8bf441958.gif) |
| **Part of the screen** | **Custom child** |
| ![In action](https://user-images.githubusercontent.com/6718144/56464215-d92a3680-63ba-11e9-9c37-d4796e992123.gif) | ![In action](https://user-images.githubusercontent.com/6718144/56464225-1b537800-63bb-11e9-9c5b-ea8632c99969.gif) |

## Support us

You can support us by becoming a patron on Patreon, any support is much appreciated.

[![Patreon](https://c5.patreon.com/external/logo/become_a_patron_button.png)](https://www.patreon.com/fireslime)




## FAQ

**Is photo_view still maintained?**
`photo_view` 0.15.0 is from April 2024 and dozens of pull requests are still open. `photo_view_ce` is a maintained fork with the same API and those fixes merged.

**photo_view loading indicator doesn't show when changing images?**
Fixed in `photo_view_ce`: the loading builder shows when the `imageProvider` changes. Use `gaplessPlayback: true` to keep the previous image until the new one is ready.

**photo_view Null check operator used on a null value?**
Fixed in `photo_view_ce` (`_ImageWrapperState.build`).

**Where do I report bugs?**
On the [issue tracker](https://github.com/Munawer-Ali/photo_view_ce/issues).
