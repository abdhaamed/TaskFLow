package web.taskflow.servlet;

import web.taskflow.dao.TaskDAO;
import web.taskflow.dao.SprintDAO;
import web.taskflow.dao.ProjectDAO;
import web.taskflow.model.Sprint;
import web.taskflow.model.Task;
import web.taskflow.model.Project;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

@WebServlet(name = "SprintServlet", urlPatterns = {"/sprint"})
public class SprintServlet extends HttpServlet {
    private SprintDAO sprintDAO;
    private TaskDAO taskDAO;
    private ProjectDAO projectDAO;

    @Override
    public void init() {
        sprintDAO = new SprintDAO();
        taskDAO = new TaskDAO();
        projectDAO = new ProjectDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        if ("view".equals(action)) {
            viewSprintDetail(request, response);
        } else {
            viewAllSprints(request, response);
        }
    }
    
    private void viewAllSprints(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Get current project
        List<Project> projects = projectDAO.getAllProjects();
        Project currentProject = null;
        
        if (!projects.isEmpty()) {
            currentProject = projects.get(0);
        }
        
        // Get all sprints
        List<Sprint> sprints = null;
        if (currentProject != null) {
            sprints = sprintDAO.getAllSprints(currentProject.getId());
        }
        
        // Set attributes
        request.setAttribute("currentProject", currentProject);
        request.setAttribute("sprints", sprints);
        
        // Forward to sprint.jsp
        request.getRequestDispatcher("/sprint/sprint.jsp").forward(request, response);
    }
    
    private void viewSprintDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        int sprintId = Integer.parseInt(request.getParameter("id"));
        Sprint sprint = sprintDAO.getSprintById(sprintId);
        
        if (sprint != null) {
            List<Task> tasks = taskDAO.getTasksBySprint(sprintId);
            sprint.setTasks(tasks);
        }
        
        request.setAttribute("sprint", sprint);
        request.getRequestDispatcher("/sprint/sprint-detail.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        switch (action) {
            case "create":
                createSprint(request);
                break;
            case "update":
                updateSprint(request);
                break;
            case "delete":
                deleteSprint(request);
                break;
            case "activate":
                activateSprint(request);
                break;
            case "complete":
                completeSprint(request);
                break;
        }
        
        response.sendRedirect(request.getContextPath() + "/sprint");
    }
    
    private void createSprint(HttpServletRequest request) {
        Sprint sprint = new Sprint();
        sprint.setProjectId(Integer.parseInt(request.getParameter("projectId")));
        sprint.setSprintName(request.getParameter("sprintName"));
        sprint.setStartDate(LocalDate.parse(request.getParameter("startDate")));
        sprint.setEndDate(LocalDate.parse(request.getParameter("endDate")));
        sprint.setStatus("PLANNING");
        
        sprintDAO.insertSprint(sprint);
    }
    
    private void updateSprint(HttpServletRequest request) {
        Sprint sprint = new Sprint();
        sprint.setId(Integer.parseInt(request.getParameter("sprintId")));
        sprint.setSprintName(request.getParameter("sprintName"));
        sprint.setStartDate(LocalDate.parse(request.getParameter("startDate")));
        sprint.setEndDate(LocalDate.parse(request.getParameter("endDate")));
        sprint.setStatus(request.getParameter("status"));
        
        sprintDAO.updateSprint(sprint);
    }
    
    private void deleteSprint(HttpServletRequest request) {
        int sprintId = Integer.parseInt(request.getParameter("sprintId"));
        sprintDAO.deleteSprint(sprintId);
    }
    
    private void activateSprint(HttpServletRequest request) {
        int sprintId = Integer.parseInt(request.getParameter("sprintId"));
        Sprint sprint = sprintDAO.getSprintById(sprintId);
        
        if (sprint != null) {
            sprint.setStatus("ACTIVE");
            sprintDAO.updateSprint(sprint);
        }
    }
    
    private void completeSprint(HttpServletRequest request) {
        int sprintId = Integer.parseInt(request.getParameter("sprintId"));
        Sprint sprint = sprintDAO.getSprintById(sprintId);
        
        if (sprint != null) {
            sprint.setStatus("COMPLETED");
            sprintDAO.updateSprint(sprint);
        }
    }
}