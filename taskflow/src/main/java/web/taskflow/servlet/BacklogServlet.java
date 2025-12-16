package web.taskflow.servlet;

import web.taskflow.dao.TaskDAO;
import web.taskflow.dao.SprintDAO;
import web.taskflow.dao.ProjectDAO;
import web.taskflow.model.Task;
import web.taskflow.model.Sprint;
import web.taskflow.model.Project;
import web.taskflow.model.TaskStatus;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

@WebServlet(name = "BacklogServlet", urlPatterns = {"/backlog"})
public class BacklogServlet extends HttpServlet {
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
        
        // Get current project
        List<Project> projects = projectDAO.getAllProjects();
        Project currentProject = null;
        
        if (!projects.isEmpty()) {
            currentProject = projects.get(0);
        }
        
        // Get backlog tasks
        List<Task> backlogTasks = taskDAO.getBacklogTasks();
        
        // Get all sprints for move task option
        List<Sprint> sprints = null;
        if (currentProject != null) {
            sprints = sprintDAO.getAllSprints(currentProject.getId());
        }
        
        // Set attributes
        request.setAttribute("currentProject", currentProject);
        request.setAttribute("backlogTasks", backlogTasks);
        request.setAttribute("sprints", sprints);
        
        // Forward to backlog.jsp
        request.getRequestDispatcher("/backlog/backlog.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        switch (action) {
            case "create":
                createTask(request);
                break;
            case "moveToSprint":
                moveTaskToSprint(request);
                break;
            case "delete":
                deleteTask(request);
                break;
        }
        
        response.sendRedirect(request.getContextPath() + "/backlog");
    }
    
    private void createTask(HttpServletRequest request) {
        Task task = new Task();
        task.setTitle(request.getParameter("title"));
        task.setDescription(request.getParameter("description"));
        task.setDeadline(LocalDate.parse(request.getParameter("deadline")));
        task.setAssignedTo(request.getParameter("assignedTo"));
        task.setStatus(TaskStatus.NO_STATUS);
        task.setProjectId(Integer.parseInt(request.getParameter("projectId")));
        task.setSprintId(null); // Backlog
        task.setPriority(Integer.parseInt(request.getParameter("priority")));
        
        taskDAO.insertTask(task);
    }
    
    private void moveTaskToSprint(HttpServletRequest request) {
        int taskId = Integer.parseInt(request.getParameter("taskId"));
        int sprintId = Integer.parseInt(request.getParameter("sprintId"));
        
        taskDAO.moveTaskToSprint(taskId, sprintId);
    }
    
    private void deleteTask(HttpServletRequest request) {
        int taskId = Integer.parseInt(request.getParameter("taskId"));
        taskDAO.deleteTask(taskId);
    }
}