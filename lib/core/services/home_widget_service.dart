import 'package:home_widget/home_widget.dart';

const String widgetGroupId = 'group.com.tasky.tasks';

Future<void> updateTaskWidget(List<String> taskTitles) async {
  final taskData = taskTitles.join('|');

  await HomeWidget.saveWidgetData<String>('widget_tasks', taskData);

  await HomeWidget.updateWidget(androidName: 'TaskWidgetReceiver');
}
