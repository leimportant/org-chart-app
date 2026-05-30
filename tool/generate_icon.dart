import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final image = img.Image(width: 1024, height: 1024);

  // Fill blue background
  img.fill(image, color: img.ColorRgba8(33, 150, 243, 255));

  final white = img.ColorRgba8(255, 255, 255, 255);

  // Root node
  img.fillCircle(image, x: 512, y: 250, radius: 80, color: white);

  // Vertical line from root
  img.fillRect(image, x1: 508, y1: 330, x2: 516, y2: 420, color: white);

  // Horizontal bar
  img.fillRect(image, x1: 280, y1: 416, x2: 744, y2: 424, color: white);

  // Left vertical
  img.fillRect(image, x1: 316, y1: 420, x2: 324, y2: 500, color: white);
  img.fillCircle(image, x: 320, y: 560, radius: 60, color: white);

  // Center vertical
  img.fillRect(image, x1: 508, y1: 420, x2: 516, y2: 500, color: white);
  img.fillCircle(image, x: 512, y: 560, radius: 60, color: white);

  // Right vertical
  img.fillRect(image, x1: 700, y1: 420, x2: 708, y2: 500, color: white);
  img.fillCircle(image, x: 704, y: 560, radius: 60, color: white);

  // Sub nodes left
  img.fillRect(image, x1: 316, y1: 620, x2: 324, y2: 700, color: white);
  img.fillCircle(image, x: 320, y: 740, radius: 40, color: white);

  // Sub nodes right
  img.fillRect(image, x1: 700, y1: 620, x2: 708, y2: 670, color: white);
  img.fillRect(image, x1: 620, y1: 666, x2: 790, y2: 674, color: white);
  img.fillRect(image, x1: 636, y1: 670, x2: 644, y2: 720, color: white);
  img.fillCircle(image, x: 640, y: 755, radius: 35, color: white);
  img.fillRect(image, x1: 770, y1: 670, x2: 778, y2: 720, color: white);
  img.fillCircle(image, x: 774, y: 755, radius: 35, color: white);

  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(image));

  // Foreground (for adaptive icon)
  final fg = img.Image(width: 1024, height: 1024);
  img.fillCircle(fg, x: 512, y: 300, radius: 70, color: white);
  img.fillRect(fg, x1: 508, y1: 370, x2: 516, y2: 440, color: white);
  img.fillRect(fg, x1: 320, y1: 436, x2: 704, y2: 444, color: white);
  img.fillRect(fg, x1: 346, y1: 440, x2: 354, y2: 510, color: white);
  img.fillCircle(fg, x: 350, y: 555, radius: 50, color: white);
  img.fillRect(fg, x1: 508, y1: 440, x2: 516, y2: 510, color: white);
  img.fillCircle(fg, x: 512, y: 555, radius: 50, color: white);
  img.fillRect(fg, x1: 670, y1: 440, x2: 678, y2: 510, color: white);
  img.fillCircle(fg, x: 674, y: 555, radius: 50, color: white);

  File('assets/icon/app_icon_fg.png').writeAsBytesSync(img.encodePng(fg));

  print('Icons generated!');
}
