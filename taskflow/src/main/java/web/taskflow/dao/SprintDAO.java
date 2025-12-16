package web.taskflow.dao;

import web.taskflow.DBConnection;
import web.taskflow.model.Sprint;
import web.taskflow.model.Task;
import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class SprintDAO {
    private TaskDAO taskDAO = new TaskDAO();
    
    // Get all sprints by project
    public List<Sprint> getAllSprints(int projectId) {
        List<Sprint> sprints = new ArrayList<>();
        String sql = "SELECT * FROM sprint WHERE project_id = ? ORDER BY start_date DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, projectId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                Sprint sprint = extractSprintFromResultSet(rs);
                sprint.setTasks(taskDAO.getTasksBySprint(sprint.getId()));
                sprints.add(sprint);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return sprints;
    }
    
    // Get sprint by ID
    public Sprint getSprintById(int id) {
        String sql = "SELECT * FROM sprint WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, id);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                Sprint sprint = extractSprintFromResultSet(rs);
                sprint.setTasks(taskDAO.getTasksBySprint(sprint.getId()));
                return sprint;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    // Get active sprint
    public Sprint getActiveSprint(int projectId) {
        String sql = "SELECT * FROM sprint WHERE project_id = ? AND status = 'ACTIVE' LIMIT 1";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, projectId);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                Sprint sprint = extractSprintFromResultSet(rs);
                sprint.setTasks(taskDAO.getTasksBySprint(sprint.getId()));
                return sprint;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    // Insert new sprint
    public boolean insertSprint(Sprint sprint) {
        String sql = "INSERT INTO sprint (project_id, sprint_name, start_date, end_date, status) " +
                     "VALUES (?, ?, ?, ?, ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            pstmt.setInt(1, sprint.getProjectId());
            pstmt.setString(2, sprint.getSprintName());
            pstmt.setDate(3, Date.valueOf(sprint.getStartDate()));
            pstmt.setDate(4, Date.valueOf(sprint.getEndDate()));
            pstmt.setString(5, sprint.getStatus());
            
            int affectedRows = pstmt.executeUpdate();
            
            if (affectedRows > 0) {
                ResultSet generatedKeys = pstmt.getGeneratedKeys();
                if (generatedKeys.next()) {
                    sprint.setId(generatedKeys.getInt(1));
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Update sprint
    public boolean updateSprint(Sprint sprint) {
        String sql = "UPDATE sprint SET sprint_name = ?, start_date = ?, end_date = ?, status = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, sprint.getSprintName());
            pstmt.setDate(2, Date.valueOf(sprint.getStartDate()));
            pstmt.setDate(3, Date.valueOf(sprint.getEndDate()));
            pstmt.setString(4, sprint.getStatus());
            pstmt.setInt(5, sprint.getId());
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Delete sprint
    public boolean deleteSprint(int id) {
        String sql = "DELETE FROM sprint WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, id);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Helper method to extract Sprint from ResultSet
    private Sprint extractSprintFromResultSet(ResultSet rs) throws SQLException {
        Sprint sprint = new Sprint();
        sprint.setId(rs.getInt("id"));
        sprint.setProjectId(rs.getInt("project_id"));
        sprint.setSprintName(rs.getString("sprint_name"));
        
        Date startDate = rs.getDate("start_date");
        if (startDate != null) {
            sprint.setStartDate(startDate.toLocalDate());
        }
        
        Date endDate = rs.getDate("end_date");
        if (endDate != null) {
            sprint.setEndDate(endDate.toLocalDate());
        }
        
        sprint.setStatus(rs.getString("status"));
        
        Timestamp createdAt = rs.getTimestamp("created_at");
        if (createdAt != null) {
            sprint.setCreatedAt(createdAt.toLocalDateTime().toLocalDate());
        }
        
        return sprint;
    }
}
