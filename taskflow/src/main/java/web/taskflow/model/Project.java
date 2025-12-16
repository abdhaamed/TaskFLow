package web.taskflow.model;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class Project {
    private int id;
    private String projectName;
    private LocalDate createdAt;
    private List<Sprint> sprints;
    private List<Task> backlogTasks;

    // Constructors
    public Project() {
        this.sprints = new ArrayList<>();
        this.backlogTasks = new ArrayList<>();
    }

    public Project(String projectName) {
        this.projectName = projectName;
        this.sprints = new ArrayList<>();
        this.backlogTasks = new ArrayList<>();
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getProjectName() {
        return projectName;
    }

    public void setProjectName(String projectName) {
        this.projectName = projectName;
    }

    public LocalDate getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDate createdAt) {
        this.createdAt = createdAt;
    }

    public List<Sprint> getSprints() {
        return sprints;
    }

    public void setSprints(List<Sprint> sprints) {
        this.sprints = sprints;
    }

    public List<Task> getBacklogTasks() {
        return backlogTasks;
    }

    public void setBacklogTasks(List<Task> backlogTasks) {
        this.backlogTasks = backlogTasks;
    }

    // Helper methods
    public void addSprint(Sprint sprint) {
        if (!sprints.contains(sprint)) {
            sprints.add(sprint);
        }
    }

    public void removeSprint(Sprint sprint) {
        sprints.remove(sprint);
    }

    public Sprint getActiveSprint() {
        return sprints.stream()
                .filter(Sprint::isActive)
                .findFirst()
                .orElse(null);
    }

    public int getTotalSprints() {
        return sprints.size();
    }

    public int getBacklogSize() {
        return backlogTasks.size();
    }

    public int getTotalTasks() {
        int sprintTasks = sprints.stream()
                .mapToInt(Sprint::getTotalTasks)
                .sum();
        return sprintTasks + backlogTasks.size();
    }

    @Override
    public String toString() {
        return "Project{" +
                "id=" + id +
                ", projectName='" + projectName + '\'' +
                ", sprints=" + sprints.size() +
                ", backlogTasks=" + backlogTasks.size() +
                '}';
    }
}