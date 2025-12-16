package web.taskflow.model;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class Sprint {
    private int id;
    private int projectId;
    private String sprintName;
    private LocalDate startDate;
    private LocalDate endDate;
    private String status; // PLANNING, ACTIVE, COMPLETED
    private LocalDate createdAt;
    private List<Task> tasks;

    // Constructors
    public Sprint() {
        this.tasks = new ArrayList<>();
        this.status = "PLANNING";
    }

    public Sprint(int projectId, String sprintName, LocalDate startDate, LocalDate endDate) {
        this.projectId = projectId;
        this.sprintName = sprintName;
        this.startDate = startDate;
        this.endDate = endDate;
        this.status = "PLANNING";
        this.tasks = new ArrayList<>();
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getProjectId() {
        return projectId;
    }

    public void setProjectId(int projectId) {
        this.projectId = projectId;
    }

    public String getSprintName() {
        return sprintName;
    }

    public void setSprintName(String sprintName) {
        this.sprintName = sprintName;
    }

    public LocalDate getStartDate() {
        return startDate;
    }

    public void setStartDate(LocalDate startDate) {
        this.startDate = startDate;
    }

    public LocalDate getEndDate() {
        return endDate;
    }

    public void setEndDate(LocalDate endDate) {
        this.endDate = endDate;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public LocalDate getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDate createdAt) {
        this.createdAt = createdAt;
    }

    public List<Task> getTasks() {
        return tasks;
    }

    public void setTasks(List<Task> tasks) {
        this.tasks = tasks;
    }

    // Helper methods
    public void addTask(Task task) {
        if (!tasks.contains(task)) {
            tasks.add(task);
        }
    }

    public void removeTask(Task task) {
        tasks.remove(task);
    }

    public boolean isActive() {
        return "ACTIVE".equals(status);
    }

    public boolean isCompleted() {
        return "COMPLETED".equals(status);
    }

    public int getTotalTasks() {
        return tasks.size();
    }

    public int getCompletedTasks() {
        return (int) tasks.stream()
                .filter(t -> t.getStatus() == TaskStatus.DONE)
                .count();
    }

    public double getProgressPercentage() {
        if (tasks.isEmpty()) return 0.0;
        return (getCompletedTasks() * 100.0) / getTotalTasks();
    }

    @Override
    public String toString() {
        return "Sprint{" +
                "id=" + id +
                ", sprintName='" + sprintName + '\'' +
                ", status='" + status + '\'' +
                ", startDate=" + startDate +
                ", endDate=" + endDate +
                '}';
    }
}
