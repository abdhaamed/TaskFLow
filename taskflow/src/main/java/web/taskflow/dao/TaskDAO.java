package web.taskflow.dao;

import web.taskflow.DBConnection;
import web.taskflow.model.Task;
import web.taskflow.model.TaskStatus;
import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class TaskDAO {
    
    // Get all tasks
    public List<Task> getAllTasks() {
        List<Task> tasks = new ArrayList<>();
        String sql = "SELECT * FROM task ORDER BY priority, deadline";
        
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                tasks.add(extractTaskFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return tasks;
    }
    
    // Get task by ID
    public Task getTaskById(int id) {
        String sql = "SELECT * FROM task WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, id);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return extractTaskFromResultSet(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    // Get tasks by status (untuk Kanban Board)
    public List<Task> getTasksByStatus(TaskStatus status) {
        List<Task> tasks = new ArrayList<>();
        String sql = "SELECT * FROM task WHERE status = ? ORDER BY priority, deadline";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, status.name());
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                tasks.add(extractTaskFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return tasks;
    }
    
    // Get backlog tasks (sprint_id is NULL)
    public List<Task> getBacklogTasks() {
        List<Task> tasks = new ArrayList<>();
        String sql = "SELECT * FROM task WHERE sprint_id IS NULL ORDER BY priority, deadline";
        
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                tasks.add(extractTaskFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return tasks;
    }
    
    // Get tasks by sprint
    public List<Task> getTasksBySprint(int sprintId) {
        List<Task> tasks = new ArrayList<>();
        String sql = "SELECT * FROM task WHERE sprint_id = ? ORDER BY priority, deadline";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, sprintId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                tasks.add(extractTaskFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return tasks;
    }
    
    // Get tasks by project
    public List<Task> getTasksByProject(int projectId) {
        List<Task> tasks = new ArrayList<>();
        String sql = "SELECT * FROM task WHERE project_id = ? ORDER BY priority, deadline";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, projectId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                tasks.add(extractTaskFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return tasks;
    }
    
    // Insert new task
    public boolean insertTask(Task task) {
        String sql = "INSERT INTO task (title, description, deadline, assigned_to, status, project_id, sprint_id, priority) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            pstmt.setString(1, task.getTitle());
            pstmt.setString(2, task.getDescription());
            pstmt.setDate(3, Date.valueOf(task.getDeadline()));
            pstmt.setString(4, task.getAssignedTo());
            pstmt.setString(5, task.getStatus().name());
            pstmt.setInt(6, task.getProjectId());
            
            if (task.getSprintId() != null) {
                pstmt.setInt(7, task.getSprintId());
            } else {
                pstmt.setNull(7, Types.INTEGER);
            }
            
            pstmt.setInt(8, task.getPriority());
            
            int affectedRows = pstmt.executeUpdate();
            
            if (affectedRows > 0) {
                ResultSet generatedKeys = pstmt.getGeneratedKeys();
                if (generatedKeys.next()) {
                    task.setId(generatedKeys.getInt(1));
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Update task
    public boolean updateTask(Task task) {
        String sql = "UPDATE task SET title = ?, description = ?, deadline = ?, assigned_to = ?, " +
                     "status = ?, sprint_id = ?, priority = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, task.getTitle());
            pstmt.setString(2, task.getDescription());
            pstmt.setDate(3, Date.valueOf(task.getDeadline()));
            pstmt.setString(4, task.getAssignedTo());
            pstmt.setString(5, task.getStatus().name());
            
            if (task.getSprintId() != null) {
                pstmt.setInt(6, task.getSprintId());
            } else {
                pstmt.setNull(6, Types.INTEGER);
            }
            
            pstmt.setInt(7, task.getPriority());
            pstmt.setInt(8, task.getId());
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Update task status
    public boolean updateTaskStatus(int taskId, TaskStatus status) {
        String sql = "UPDATE task SET status = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, status.name());
            pstmt.setInt(2, taskId);
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Move task to sprint
    public boolean moveTaskToSprint(int taskId, Integer sprintId) {
        String sql = "UPDATE task SET sprint_id = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            if (sprintId != null) {
                pstmt.setInt(1, sprintId);
            } else {
                pstmt.setNull(1, Types.INTEGER);
            }
            
            pstmt.setInt(2, taskId);
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Delete task
    public boolean deleteTask(int id) {
        String sql = "DELETE FROM task WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, id);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Helper method to extract Task from ResultSet
    private Task extractTaskFromResultSet(ResultSet rs) throws SQLException {
        Task task = new Task();
        task.setId(rs.getInt("id"));
        task.setTitle(rs.getString("title"));
        task.setDescription(rs.getString("description"));
        
        Date deadlineDate = rs.getDate("deadline");
        if (deadlineDate != null) {
            task.setDeadline(deadlineDate.toLocalDate());
        }
        
        task.setAssignedTo(rs.getString("assigned_to"));
        task.setStatus(TaskStatus.fromString(rs.getString("status")));
        task.setProjectId(rs.getInt("project_id"));
        
        int sprintId = rs.getInt("sprint_id");
        if (!rs.wasNull()) {
            task.setSprintId(sprintId);
        }
        
        task.setPriority(rs.getInt("priority"));
        
        Timestamp createdAt = rs.getTimestamp("created_at");
        if (createdAt != null) {
            task.setCreatedAt(createdAt.toLocalDateTime().toLocalDate());
        }
        
        Timestamp updatedAt = rs.getTimestamp("updated_at");
        if (updatedAt != null) {
            task.setUpdatedAt(updatedAt.toLocalDateTime().toLocalDate());
        }
        
        return task;
    }
}