import 'package:flutter/material.dart';

/// The padding of a list that fills the page: [padding], plus room at the end for the phone's own
/// buttons or the line at the bottom of an iPhone, so nothing ends up under them. Use it for lists
/// that reach the bottom of the screen, not for lists above a bar like QuizBottomBar.
EdgeInsets pagePadding(BuildContext context, EdgeInsets padding) =>
    padding.copyWith(bottom: padding.bottom + MediaQuery.paddingOf(context).bottom);

/// The colour of a page in a book: warm paper, or a hint of it in dark mode, where the text is light.
Color paperColor(ColorScheme scheme) =>
    Color.alphaBlend(const Color(0xFFFFF4D6).withValues(alpha: scheme.brightness == Brightness.dark ? 0.07 : 0.5), scheme.surface);
