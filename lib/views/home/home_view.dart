import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:todo_app/Screens/about_view.dart';
import 'package:todo_app/Screens/setting_view.dart'
    show SettingsScreen, SettingsView;
import 'package:todo_app/Screens/stats.dart';
import 'package:todo_app/utils/app_colors.dart';
import 'package:todo_app/utils/app_constant.dart';
import 'package:todo_app/utils/app_str.dart';
import 'package:todo_app/views/home/widgets/task_widget.dart';
import 'package:todo_app/views/tasks/task_view.dart';
import '../../main.dart';
import '../../models/task.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  _HomeViewState createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>
    with SingleTickerProviderStateMixin {
  final ZoomDrawerController zoomDrawerController = ZoomDrawerController();
  late AnimationController menuController;

  bool isDrawerOpen = false;

  int checkDoneTask(List<Task> task) {
    return task.where((t) => t.isCompleted).length;
  }

  dynamic valueOfTheIndicator(List<Task> task) {
    return task.isNotEmpty ? task.length : 3;
  }

  @override
  void initState() {
    super.initState();
    menuController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  void toggleDrawer() {
    setState(() {
      isDrawerOpen = !isDrawerOpen;
      if (isDrawerOpen) {
        menuController.forward();
        zoomDrawerController.open?.call();
      } else {
        menuController.reverse();
        zoomDrawerController.close?.call();
      }
    });
  }

  @override
  void dispose() {
    menuController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = BaseWidget.of(context);
    var textTheme = Theme.of(context).textTheme;

    return ValueListenableBuilder(
      valueListenable: base.dataStore.listenToTask(),
      builder: (ctx, Box<Task> box, Widget? child) {
        var tasks = box.values.toList();
        tasks.sort(((a, b) => a.createdAtDate.compareTo(b.createdAtDate)));

        return ZoomDrawer(
          controller: zoomDrawerController,
          style: DrawerStyle.style1,
          menuScreen: MySlider(),
          mainScreen: Scaffold(
            backgroundColor: Colors.white,
            floatingActionButton: const FAB(),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    /// Top Row: Progress + Title + Menu Button
                    LayoutBuilder(
                      builder: (context, constraints) {
                        double progressSize = constraints.maxWidth * 0.08;
                        double spacing = constraints.maxWidth * 0.04;

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Menu Button
                            IconButton(
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              icon: AnimatedIcon(
                                icon: AnimatedIcons.menu_close,
                                progress: menuController,
                                size: 40,
                                color: MyColors.primaryColor,
                              ),
                              onPressed: toggleDrawer,
                            ),
                            SizedBox(width: spacing),
                            SizedBox(
                              width: progressSize,
                              height: progressSize,
                              child: CircularProgressIndicator(
                                valueColor: const AlwaysStoppedAnimation(
                                  MyColors.primaryColor,
                                ),
                                backgroundColor: Colors.grey[300],
                                value:
                                    checkDoneTask(tasks) /
                                    valueOfTheIndicator(tasks),
                              ),
                            ),
                            SizedBox(width: spacing),
                            Flexible(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      MyString.mainTitle,
                                      style: textTheme.displayLarge,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      "${checkDoneTask(tasks)} of ${tasks.length} task",
                                      style: textTheme.titleMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 16),
                    const Divider(thickness: 2),

                    /// Bottom: Task List or Empty State
                    Expanded(
                      child: tasks.isNotEmpty
                          ? ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: tasks.length,
                              itemBuilder: (context, index) {
                                var task = tasks[index];
                                return Dismissible(
                                  key: Key(task.id),
                                  direction: DismissDirection.horizontal,
                                  background: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Icon(
                                        Icons.delete_outline,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        MyString.deletedTask,
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                  onDismissed: (direction) {
                                    base.dataStore.dalateTask(task: task);
                                  },
                                  child: TaskWidget(
                                    task: task,
                                    priorityColor: Colors.green,
                                  ),
                                );
                              },
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.5,
                                  height:
                                      MediaQuery.of(context).size.width * 0.5,
                                  child: Lottie.asset(
                                    lottieURL,
                                    animate: tasks.isEmpty,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(MyString.doneAllTask),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          borderRadius: 24.0,
          showShadow: true,
          slideWidth: MediaQuery.of(context).size.width * 0.65,
          angle: 0.0,
        );
      },
    );
  }
}

/// Drawer Slider
class MySlider extends StatelessWidget {
  MySlider({Key? key}) : super(key: key);

  final List<IconData> icons = [
    CupertinoIcons.home,
    CupertinoIcons.chart_bar,
    CupertinoIcons.settings,
    CupertinoIcons.info_circle_fill,
  ];

  final List<String> texts = ["Home", "Status", "Settings", "About"];

  final List<Widget> screens = const [
    HomeView(), // HomeView already main screen, so we can keep placeholder
    Stats(),
    SettingsScreen(),
    AboutDialog(),
  ];

  @override
  Widget build(BuildContext context) {
    var textTheme = Theme.of(context).textTheme;

    final base = BaseWidget.of(context);

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 12),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: MyColors.primaryGradientColor,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ValueListenableBuilder(
          valueListenable: base.dataStore.listenToTask(),
          builder: (ctx, Box<Task> box, Widget? child) {
            final tasks = box.values.toList();
            final done = tasks.where((t) => t.isCompleted).length;
            final pending = tasks.where((t) => !t.isCompleted).length;
            final today = tasks.where((t) {
              final now = DateTime.now();
              return t.createdAtDate.year == now.year &&
                  t.createdAtDate.month == now.month &&
                  t.createdAtDate.day == now.day;
            }).length;

            return Column(
              children: [
                /// 🔹 Productivity Stats (Dynamic)
                Text(
                  "Your Productivity",
                  style: textTheme.displayMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        Text(
                          "$done",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          "Done",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          "$pending",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          "Pending",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          "$today",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          "Today",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                const Divider(color: Colors.white30, thickness: 1),

                /// 🔹 Motivational Quote
                const SizedBox(height: 12),
                Text(
                  "“Small progress is still progress 💪”",
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 20),

                /// 🔹 Drawer Items
                Expanded(
                  child: ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: icons.length,
                    itemBuilder: (ctx, i) {
                      return InkWell(
                        onTap: () {
                          Navigator.of(
                            context,
                          ).push(MaterialPageRoute(builder: (_) => screens[i]));
                        },
                        child: Container(
                          margin: const EdgeInsets.all(5),
                          child: ListTile(
                            leading: Icon(
                              icons[i],
                              color: Colors.white,
                              size: 28,
                            ),
                            title: Text(
                              texts[i],
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Floating Action Button
class FAB extends StatelessWidget {
  const FAB({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          CupertinoPageRoute(
            builder: (context) => TaskView(
              taskControllerForSubtitle: null,
              taskControllerForTitle: null,
              task: null,
            ),
          ),
        );
      },
      child: Material(
        borderRadius: BorderRadius.circular(15),
        elevation: 10,
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: MyColors.primaryColor,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Center(child: Icon(Icons.add, color: Colors.white)),
        ),
      ),
    );
  }
}
