import 'package:flutter/material.dart';

class Breakpoints {
  static const double mobileMax = 600;
  static const double tabletMax = 1024;
}


class ScreenType {
  final BuildContext context;
  ScreenType(this.context);

  double get width => MediaQuery.of(context).size.width;
  double get height => MediaQuery.of(context).size.height;

  bool get isMobile => width <= Breakpoints.mobileMax;
  bool get isTablet =>
      width > Breakpoints.mobileMax && width <= Breakpoints.tabletMax;
  bool get isDesktop => width > Breakpoints.tabletMax;
}


class ResponsiveLayout extends StatelessWidget {
  final WidgetBuilder? mobileBuilder;
  final WidgetBuilder? tabletBuilder;
  final WidgetBuilder? desktopBuilder;

  const ResponsiveLayout({
    Key? key,
    this.mobileBuilder,
    this.tabletBuilder,
    this.desktopBuilder,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screen = ScreenType(context);

    if (screen.isDesktop && desktopBuilder != null) {
      return desktopBuilder!(context);
    } else if (screen.isTablet && tabletBuilder != null) {
      return tabletBuilder!(context);
    } else if (mobileBuilder != null) {
      return mobileBuilder!(context);
    }

    return (desktopBuilder ?? tabletBuilder ?? mobileBuilder)!(context);
  }
}

class ResponsiveScaffold extends StatelessWidget {
  final Widget body;
  final Widget? drawerContent;
  final Widget? sideNav;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;

  const ResponsiveScaffold({
    Key? key,
    required this.body,
    this.drawerContent,
    this.sideNav,
    this.appBar,
    this.floatingActionButton,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screen = ScreenType(context);

    if (screen.isDesktop) {
      // Desktop: side nav + content
      return Scaffold(
        appBar: appBar,
        body: Row(
          children: [
            Container(
              width: 260,
              height: double.infinity,
              child: sideNav ?? drawerContent ?? _defaultSideNav(context),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(color: Theme.of(context).dividerColor),
                ),
              ),
            ),
            Expanded(child: body),
          ],
        ),
        floatingActionButton: floatingActionButton,
      );
    } else {
      return Scaffold(
        appBar: appBar,
        drawer: drawerContent != null ? Drawer(child: drawerContent) : null,
        body: body,
        floatingActionButton: floatingActionButton,
      );
    }
  }

  Widget _defaultSideNav(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        DrawerHeader(child: Text('Navigation')),
        ListTile(title: Text('Home'), onTap: () => Navigator.pop(context)),
        ListTile(title: Text('Settings'), onTap: () => Navigator.pop(context)),
      ],
    );
  }
}


class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const ResponsiveGrid({
    Key? key,
    required this.children,
    this.spacing = 12,
  }) : super(key: key);

  int _columns(BuildContext context) {
    final screen = ScreenType(context);
    if (screen.isDesktop) return 4;
    if (screen.isTablet) return 3;
    return 1; 
  }

  @override
  Widget build(BuildContext context) {
    final cols = _columns(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: children
              .map(
                (w) => SizedBox(
                  width: (constraints.maxWidth - (cols - 1) * spacing) / cols,
                  child: w,
                ),
              )
              .toList(),
        );
      },
    );
  }
}

double adaptiveFontSize(BuildContext context, double baseSize) {
  final screen = ScreenType(context);
  if (screen.isDesktop) return baseSize * 1.25;
  if (screen.isTablet) return baseSize * 1.1;
  return baseSize;
}
