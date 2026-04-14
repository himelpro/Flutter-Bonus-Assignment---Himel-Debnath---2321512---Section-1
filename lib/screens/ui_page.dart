import 'package:flutter/material.dart';
import 'package:flutter_ui_class/data/task_repository.dart';
import 'package:flutter_ui_class/models/task_model.dart';
import 'package:flutter_ui_class/screens/add_task_page.dart';
import 'package:flutter_ui_class/widgets/task_card_widget.dart';
class UiPage extends StatefulWidget {
  const UiPage({super.key});

  @override
  State<UiPage> createState() => _UiPageState();
}

class _UiPageState extends State<UiPage> {


  final TaskRepository _taskRepository = TaskRepository();

  @override
  Widget build(BuildContext context) {
    print("Building UI Page...");
    

    return Scaffold(
      appBar: AppBar(
        title: Text("UI PAGE"),
        backgroundColor: Colors.purpleAccent,
      ),

      body: StreamBuilder<List<TaskModel>>(
        stream: _taskRepository.getTasksStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error fetching tasks"));
          }

          final tasks = snapshot.data ?? [];

          if (tasks.isEmpty) {
            return Center(child: Text("No tasks found. Add a task."));
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                
                String taskSubtitle = "Assigned to: ${task.assignedTo}\nPhone: ${task.phoneNumber}\nDescription: ${task.description}";

                return TaskCardWidget(
                  title: task.title,
                  subtitle: taskSubtitle,
                  onDelete: () => _taskRepository.deleteTask(task.id),
                );
              },
            ),
          );
        }
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context)
          .push(MaterialPageRoute(builder: (context) => AddTaskPage()));
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.purpleAccent,
      ),
    );
  }
}
