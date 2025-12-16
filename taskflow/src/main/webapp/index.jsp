<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="web.taskflow.model.Task" %>
<%@ page import="web.taskflow.model.Sprint" %>
<%@ page import="web.taskflow.model.Project" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>TaskFlow</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/public/style/app.css">
        <link rel="stylesheet" href="<%= request.getContextPath() %>/public/css/project.css">
    </head>

    <body>
        <%
            Project currentProject = (Project) request.getAttribute("currentProject");
            Sprint activeSprint = (Sprint) request.getAttribute("activeSprint");
            
            @SuppressWarnings("unchecked")
            List<Task> todoTasks = (List<Task>) request.getAttribute("todoTasks");
            @SuppressWarnings("unchecked")
            List<Task> inProgressTasks = (List<Task>) request.getAttribute("inProgressTasks");
            @SuppressWarnings("unchecked")
            List<Task> doneTasks = (List<Task>) request.getAttribute("doneTasks");
            
            if (todoTasks == null) todoTasks = new java.util.ArrayList<>();
            if (inProgressTasks == null) inProgressTasks = new java.util.ArrayList<>();
            if (doneTasks == null) doneTasks = new java.util.ArrayList<>();
        %>

        <!-- Sidebar -->
        <div class="sidebar">
            <div class="user-profile">
                <div class="user-avatar"></div>
                <div class="user-info">
                    <h3>Sara Cooper</h3>
                    <p>sara.cruz@example.com</p>
                </div>
            </div>

            <div class="nav-menu">
                <a href="<%= request.getContextPath() %>/dashboard" class="nav-item active">Project</a>
                <a href="<%= request.getContextPath() %>/sprint" class="nav-item">Sprint</a>
                <a href="<%= request.getContextPath() %>/backlog" class="nav-item">Backlog</a>
            </div>
        </div>

        <!-- Main Content -->
        <div class="main-content">
            <div class="content-area">
                <div class="page-header">
                    <h1>
                        <%= currentProject != null ? currentProject.getProjectName() : "Task Project" %>
                    </h1>
                    <% if (activeSprint != null) { %>
                        <p style="color: #666; font-size: 14px; margin-top: 5px;">
                            Active Sprint: <%= activeSprint.getSprintName() %> 
                            (<%= activeSprint.getStartDate() %> - <%= activeSprint.getEndDate() %>)
                        </p>
                    <% } %>
                </div>

                <div class="toolbar">
                    <div class="toolbar-right">
                        <button class="add-board-btn" onclick="openAddTask()">+ Add Task</button>
                    </div>
                </div>

                <!-- KANBAN BOARD -->
                <div class="kanban-board">
                    <!-- TODO COLUMN -->
                    <div class="kanban-column" data-status="TODO">
                        <div class="column-header in-process">
                            <div class="column-title">Todo <span class="column-count"><%= todoTasks.size() %></span></div>
                            <div class="column-actions">
                                <button onclick="openAddTaskWithStatus('TODO')">+</button>
                                <button>⋯</button>
                            </div>
                        </div>
                        <div class="new-board-card" onclick="openAddTaskWithStatus('TODO')">+ New Task</div>

                        <% for (Task task : todoTasks) { 
                            String title = task.getTitle().replace("'", "\\'").replace("\"", "&quot;");
                            String desc = task.getDescription().replace("'", "\\'").replace("\"", "&quot;");
                            String assigned = task.getAssignedTo().replace("'", "\\'").replace("\"", "&quot;");
                        %>
                            <div class="product-card" data-task-id="<%= task.getId() %>" draggable="true">
                                <div class="product-info">
                                    <div class="product-details">
                                        <div class="product-name"><%= task.getTitle() %></div>
                                        <div class="product-variant"><%= task.getDescription() %></div>
                                    </div>
                                </div>
                                <div class="product-footer">
                                    <span class="product-id">Assigned: <%= task.getAssignedTo() %></span>
                                    <span class="product-date"><%= task.getDeadline() %></span>
                                </div>
                                <div class="product-footer">
                                    <span class="product-id" style="background: <%= task.getPriority() == 1 ? "#ff6b6b" : task.getPriority() == 2 ? "#ffa500" : "#4caf50" %>; color: white; padding: 2px 8px; border-radius: 3px; font-size: 11px;">
                                        P<%= task.getPriority() %>
                                    </span>
                                    <% if (task.getSprintId() != null) { %>
                                        <span class="product-date" style="font-size: 11px;">Sprint <%= task.getSprintId() %></span>
                                    <% } %>
                                </div>
                                <button class="task-edit-btn" 
                                        onclick="openEditTask(<%= task.getId() %>, '<%= title %>', '<%= desc %>', '<%= task.getDeadline() %>', '<%= assigned %>', '<%= task.getStatus() %>', <%= task.getProjectId() %>, <%= task.getSprintId() != null ? task.getSprintId() : "null" %>, <%= task.getPriority() %>)">
                                    Edit
                                </button>
                            </div>
                        <% } %>
                    </div>

                    <!-- IN PROGRESS COLUMN -->
                    <div class="kanban-column" data-status="IN_PROGRESS">
                        <div class="column-header in-progress">
                            <div class="column-title">In Progress <span class="column-count"><%= inProgressTasks.size() %></span></div>
                            <div class="column-actions">
                                <button onclick="openAddTaskWithStatus('IN_PROGRESS')">+</button>
                                <button>⋯</button>
                            </div>
                        </div>
                        <div class="new-board-card" onclick="openAddTaskWithStatus('IN_PROGRESS')">+ New Task</div>

                        <% for (Task task : inProgressTasks) { 
                            String title = task.getTitle().replace("'", "\\'").replace("\"", "&quot;");
                            String desc = task.getDescription().replace("'", "\\'").replace("\"", "&quot;");
                            String assigned = task.getAssignedTo().replace("'", "\\'").replace("\"", "&quot;");
                        %>
                            <div class="product-card" data-task-id="<%= task.getId() %>" draggable="true">
                                <div class="product-info">
                                    <div class="product-details">
                                        <div class="product-name"><%= task.getTitle() %></div>
                                        <div class="product-variant"><%= task.getDescription() %></div>
                                    </div>
                                </div>
                                <div class="product-footer">
                                    <span class="product-id">Assigned: <%= task.getAssignedTo() %></span>
                                    <span class="product-date"><%= task.getDeadline() %></span>
                                </div>
                                <div class="product-footer">
                                    <span class="product-id" style="background: <%= task.getPriority() == 1 ? "#ff6b6b" : task.getPriority() == 2 ? "#ffa500" : "#4caf50" %>; color: white; padding: 2px 8px; border-radius: 3px; font-size: 11px;">
                                        P<%= task.getPriority() %>
                                    </span>
                                    <% if (task.getSprintId() != null) { %>
                                        <span class="product-date" style="font-size: 11px;">Sprint <%= task.getSprintId() %></span>
                                    <% } %>
                                </div>
                                <button class="task-edit-btn" 
                                        onclick="openEditTask(<%= task.getId() %>, '<%= title %>', '<%= desc %>', '<%= task.getDeadline() %>', '<%= assigned %>', '<%= task.getStatus() %>', <%= task.getProjectId() %>, <%= task.getSprintId() != null ? task.getSprintId() : "null" %>, <%= task.getPriority() %>)">
                                    Edit
                                </button>
                            </div>
                        <% } %>
                    </div>

                    <!-- DONE COLUMN -->
                    <div class="kanban-column" data-status="DONE">
                        <div class="column-header done">
                            <div class="column-title">Done <span class="column-count"><%= doneTasks.size() %></span></div>
                            <div class="column-actions">
                                <button onclick="openAddTaskWithStatus('DONE')">+</button>
                                <button>⋯</button>
                            </div>
                        </div>
                        <div class="new-board-card" onclick="openAddTaskWithStatus('DONE')">+ New Task</div>

                        <% for (Task task : doneTasks) { 
                            String title = task.getTitle().replace("'", "\\'").replace("\"", "&quot;");
                            String desc = task.getDescription().replace("'", "\\'").replace("\"", "&quot;");
                            String assigned = task.getAssignedTo().replace("'", "\\'").replace("\"", "&quot;");
                        %>
                            <div class="product-card" data-task-id="<%= task.getId() %>" draggable="true">
                                <div class="product-info">
                                    <div class="product-details">
                                        <div class="product-name"><%= task.getTitle() %></div>
                                        <div class="product-variant"><%= task.getDescription() %></div>
                                    </div>
                                </div>
                                <div class="product-footer">
                                    <span class="product-id">Assigned: <%= task.getAssignedTo() %></span>
                                    <span class="product-date"><%= task.getDeadline() %></span>
                                </div>
                                <div class="product-footer">
                                    <span class="product-id" style="background: <%= task.getPriority() == 1 ? "#ff6b6b" : task.getPriority() == 2 ? "#ffa500" : "#4caf50" %>; color: white; padding: 2px 8px; border-radius: 3px; font-size: 11px;">
                                        P<%= task.getPriority() %>
                                    </span>
                                    <% if (task.getSprintId() != null) { %>
                                        <span class="product-date" style="font-size: 11px;">Sprint <%= task.getSprintId() %></span>
                                    <% } %>
                                </div>
                                <button class="task-edit-btn" 
                                        onclick="openEditTask(<%= task.getId() %>, '<%= title %>', '<%= desc %>', '<%= task.getDeadline() %>', '<%= assigned %>', '<%= task.getStatus() %>', <%= task.getProjectId() %>, <%= task.getSprintId() != null ? task.getSprintId() : "null" %>, <%= task.getPriority() %>)">
                                    Edit
                                </button>
                            </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>

        <!-- MODAL TASK -->
        <div id="taskModal" class="task-modal">
            <div class="task-modal-content">
                <h2 id="taskModalTitle">Add Task</h2>

                <form id="taskForm" method="POST" action="<%= request.getContextPath() %>/task">
                    <input type="hidden" id="taskAction" name="action" value="create">
                    <input type="hidden" id="taskId" name="taskId" value="">
                    <input type="hidden" name="redirect" value="/dashboard">
                    <input type="hidden" id="taskProjectId" name="projectId" value="<%= currentProject != null ? currentProject.getId() : 1 %>">

                    <label>Title</label>
                    <input id="taskTitle" name="title" type="text" required>

                    <label>Description</label>
                    <textarea id="taskDescription" name="description" required></textarea>

                    <label>Deadline</label>
                    <input id="taskDeadline" name="deadline" type="date" required>

                    <label>Assigned To</label>
                    <input id="taskAssignedTo" name="assignedTo" type="text" required>

                    <label>Status</label>
                    <select id="taskStatus" name="status">
                        <option value="TODO">TODO</option>
                        <option value="IN_PROGRESS">IN_PROGRESS</option>
                        <option value="DONE">DONE</option>
                        <option value="NO_STATUS">NO_STATUS</option>
                    </select>

                    <label>Sprint (Optional)</label>
                    <select id="taskSprintId" name="sprintId">
                        <option value="">-- Backlog --</option>
                        <% if (activeSprint != null) { %>
                            <option value="<%= activeSprint.getId() %>"><%= activeSprint.getSprintName() %></option>
                        <% } %>
                    </select>

                    <label>Priority</label>
                    <select id="taskPriority" name="priority">
                        <option value="1">High (P1)</option>
                        <option value="2">Medium (P2)</option>
                        <option value="3">Low (P3)</option>
                    </select>

                    <div class="task-modal-actions">
                        <button type="submit" class="add-board-btn" id="taskSaveBtn">Save Task</button>
                        <button type="button" class="cancel-btn" onclick="closeTaskModal()">Cancel</button>
                        <button type="button" class="delete-btn" id="taskDeleteBtn" style="display:none; background: #ff4444;" onclick="deleteTask()">Delete</button>
                    </div>
                </form>
            </div>
        </div>

        <script>
            let isEditMode = false;
            let currentTaskId = null;

            function openAddTask() {
                isEditMode = false;
                currentTaskId = null;
                document.getElementById("taskModalTitle").innerText = "Create New Task";
                document.getElementById("taskSaveBtn").innerText = "Create Task";
                document.getElementById("taskAction").value = "create";
                document.getElementById("taskDeleteBtn").style.display = "none";
                clearForm();
                document.getElementById("taskModal").style.display = "flex";
            }

            function openAddTaskWithStatus(status) {
                openAddTask();
                document.getElementById("taskStatus").value = status;
            }

            function openEditTask(id, title, desc, deadline, assigned, status, projectId, sprintId, priority) {
                isEditMode = true;
                currentTaskId = id;
                document.getElementById("taskModalTitle").innerText = "Edit Task";
                document.getElementById("taskSaveBtn").innerText = "Update Task";
                document.getElementById("taskAction").value = "update";
                document.getElementById("taskDeleteBtn").style.display = "inline-block";

                document.getElementById("taskId").value = id;
                document.getElementById("taskTitle").value = title;
                document.getElementById("taskDescription").value = desc;
                document.getElementById("taskDeadline").value = deadline;
                document.getElementById("taskAssignedTo").value = assigned;
                document.getElementById("taskStatus").value = status;
                document.getElementById("taskProjectId").value = projectId;
                document.getElementById("taskSprintId").value = sprintId === null ? '' : sprintId;
                document.getElementById("taskPriority").value = priority;

                document.getElementById("taskModal").style.display = "flex";
            }

            function closeTaskModal() {
                document.getElementById("taskModal").style.display = "none";
                clearForm();
            }

            function clearForm() {
                document.getElementById("taskId").value = "";
                document.getElementById("taskTitle").value = "";
                document.getElementById("taskDescription").value = "";
                document.getElementById("taskDeadline").value = "";
                document.getElementById("taskAssignedTo").value = "";
                document.getElementById("taskStatus").value = "TODO";
                document.getElementById("taskSprintId").value = "";
                document.getElementById("taskPriority").value = "1";
            }

            function deleteTask() {
                if (!currentTaskId) return;
                
                if (confirm("Are you sure you want to delete this task?")) {
                    const form = document.getElementById("taskForm");
                    document.getElementById("taskAction").value = "delete";
                    form.submit();
                }
            }

            window.onclick = function(event) {
                const modal = document.getElementById("taskModal");
                if (event.target == modal) {
                    closeTaskModal();
                }
            }

            // Drag and Drop functionality
            document.addEventListener('DOMContentLoaded', function() {
                const cards = document.querySelectorAll('.product-card');
                const columns = document.querySelectorAll('.kanban-column');

                cards.forEach(card => {
                    card.addEventListener('dragstart', function(e) {
                        e.dataTransfer.effectAllowed = 'move';
                        e.dataTransfer.setData('text/plain', this.dataset.taskId);
                        this.style.opacity = '0.5';
                    });

                    card.addEventListener('dragend', function() {
                        this.style.opacity = '1';
                    });
                });

                columns.forEach(column => {
                    column.addEventListener('dragover', function(e) {
                        e.preventDefault();
                        e.dataTransfer.dropEffect = 'move';
                    });

                    column.addEventListener('drop', function(e) {
                        e.preventDefault();
                        const taskId = e.dataTransfer.getData('text/plain');
                        const newStatus = this.dataset.status;

                        updateTaskStatus(taskId, newStatus);
                    });
                });
            });

            function updateTaskStatus(taskId, newStatus) {
                const formData = new FormData();
                formData.append('action', 'updateStatus');
                formData.append('taskId', taskId);
                formData.append('status', newStatus);

                fetch('<%= request.getContextPath() %>/dashboard', {
                    method: 'POST',
                    body: formData
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        window.location.reload();
                    } else {
                        alert('Failed to update task status');
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('Error updating task status');
                });
            }
        </script>
    </body>
</html>