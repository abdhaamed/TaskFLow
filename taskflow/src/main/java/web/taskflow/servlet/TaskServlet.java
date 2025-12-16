package web.taskflow.servlet;

import web.taskflow.dao.TaskDAO;
import web.taskflow.model.Task;
import web.taskflow.model.TaskStatus;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;

@WebServlet(name = "TaskServlet", urlPatterns = {"/task"})
public class TaskServlet extends HttpServlet {

    private TaskDAO taskDAO;

    @Override
    public void init() {
        taskDAO = new TaskDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if ("edit".equals(action)) {
            int taskId = Integer.parseInt(request.getParameter("id"));
            Task task = taskDAO.getTaskById(taskId);

            request.setAttribute("task", task);
            request.getRequestDispatcher("/task/edit-task.jsp").forward(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        String redirectUrl = request.getParameter("redirect");

        if (redirectUrl == null || redirectUrl.isEmpty()) {
            redirectUrl = "/dashboard";
        }

        switch (action) {
            case "create":
                createTask(request);
                break;
            case "update":
                updateTask(request);
                break;
            case "delete":
                deleteTask(request);
                break;
            case "updateStatus":
                updateTaskStatus(request);
                break;
        }

        response.sendRedirect(request.getContextPath() + redirectUrl);
    }

    private void createTask(HttpServletRequest request) {
        Task task = new Task();
        task.setTitle(request.getParameter("title"));
        task.setDescription(request.getParameter("description"));
        task.setDeadline(LocalDate.parse(request.getParameter("deadline")));
        task.setAssignedTo(request.getParameter("assignedTo"));

        String statusStr = request.getParameter("status");
        task.setStatus(TaskStatus.fromString(statusStr));

        task.setProjectId(Integer.parseInt(request.getParameter("projectId")));

        String sprintIdStr = request.getParameter("sprintId");
        if (sprintIdStr != null && !sprintIdStr.isEmpty()) {
            task.setSprintId(Integer.parseInt(sprintIdStr));
        }

        task.setPriority(Integer.parseInt(request.getParameter("priority")));

        taskDAO.insertTask(task);
    }

    private void updateTask(HttpServletRequest request) {
        int taskId = Integer.parseInt(request.getParameter("taskId"));
        Task task = taskDAO.getTaskById(taskId);

        if (task != null) {
            // Jika ada parameter title, desc, dll → update semua
            if (request.getParameter("title") != null) {
                task.setTitle(request.getParameter("title"));
                task.setDescription(request.getParameter("description"));
                task.setDeadline(LocalDate.parse(request.getParameter("deadline")));
                task.setAssignedTo(request.getParameter("assignedTo"));
                task.setStatus(TaskStatus.fromString(request.getParameter("status")));
                task.setPriority(Integer.parseInt(request.getParameter("priority")));
            }

            // Update sprintId (bisa null untuk remove dari sprint)
            String sprintIdStr = request.getParameter("sprintId");
            if (sprintIdStr != null) {
                if (sprintIdStr.isEmpty()) {
                    task.setSprintId(null); // Remove from sprint
                } else {
                    task.setSprintId(Integer.parseInt(sprintIdStr));
                }
            }

            taskDAO.updateTask(task);
        }
    }

    private void deleteTask(HttpServletRequest request) {
        int taskId = Integer.parseInt(request.getParameter("taskId"));
        taskDAO.deleteTask(taskId);
    }

    private void updateTaskStatus(HttpServletRequest request) {
        int taskId = Integer.parseInt(request.getParameter("taskId"));
        String statusStr = request.getParameter("status");
        TaskStatus newStatus = TaskStatus.fromString(statusStr);

        taskDAO.updateTaskStatus(taskId, newStatus);
    }
}
