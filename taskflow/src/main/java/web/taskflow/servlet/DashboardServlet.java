package web.taskflow.servlet;

import web.taskflow.dao.TaskDAO;
import web.taskflow.dao.SprintDAO;
import web.taskflow.dao.ProjectDAO;
import web.taskflow.model.Task;
import web.taskflow.model.TaskStatus;
import web.taskflow.model.Sprint;
import web.taskflow.model.Project;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet(name = "DashboardServlet", urlPatterns = {"/" ,"/dashboard"})
public class DashboardServlet extends HttpServlet {
    private TaskDAO taskDAO;
    private SprintDAO sprintDAO;
    private ProjectDAO projectDAO;

    @Override
    public void init() {
        taskDAO = new TaskDAO();
        sprintDAO = new SprintDAO();
        projectDAO = new ProjectDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Get current project (default to first project)
        List<Project> projects = projectDAO.getAllProjects();
        Project currentProject = null;
        
        if (!projects.isEmpty()) {
            currentProject = projects.get(0);
        }
        
        // Get Kanban Board data
        List<Task> todoTasks = taskDAO.getTasksByStatus(TaskStatus.TODO);
        List<Task> inProgressTasks = taskDAO.getTasksByStatus(TaskStatus.IN_PROGRESS);
        List<Task> doneTasks = taskDAO.getTasksByStatus(TaskStatus.DONE);
        
        // Get active sprint
        Sprint activeSprint = null;
        if (currentProject != null) {
            activeSprint = sprintDAO.getActiveSprint(currentProject.getId());
        }
        
        // Set attributes
        request.setAttribute("currentProject", currentProject);
        request.setAttribute("activeSprint", activeSprint);
        request.setAttribute("todoTasks", todoTasks);
        request.setAttribute("inProgressTasks", inProgressTasks);
        request.setAttribute("doneTasks", doneTasks);
        
        // Forward to index.jsp
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        if ("updateStatus".equals(action)) {
            // Update task status via AJAX
            int taskId = Integer.parseInt(request.getParameter("taskId"));
            String statusStr = request.getParameter("status");
            TaskStatus newStatus = TaskStatus.fromString(statusStr);
            
            boolean success = taskDAO.updateTaskStatus(taskId, newStatus);
            
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": " + success + "}");
        } else {
            response.sendRedirect(request.getContextPath() + "/dashboard");
        }
    }
}