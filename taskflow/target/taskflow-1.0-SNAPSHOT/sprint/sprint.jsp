<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="web.taskflow.model.Sprint" %>
<%@ page import="web.taskflow.model.Task" %>
<%@ page import="web.taskflow.model.Project" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>TaskFlow - Sprint Management</title>
        <link rel="stylesheet" href="<%= request.getContextPath()%>/public/style/app.css">
    </head>
    <style>
        /* Main Content */
        .main-content {
            flex: 1;
            background: #f9fafb;
            padding: 20px;
        }

        .card {
            background: #fff;
            padding: 24px;
            border-radius: 8px;
            margin-top: 20px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.1);
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 16px;
        }
        .data-table th, .data-table td {
            padding: 12px;
            border-bottom: 1px solid #f3f4f6;
            font-size: 14px;
        }
        .sprint-header {
            background: #f3f4f6;
            font-weight: 600;
        }
        .status-badge {
            padding: 4px 10px;
            border-radius: 12px;
            font-size: 12px;
        }
        .todo {
            background: #fef3c7;
            color: #d97706;
        }
        .in-progress {
            background: #dbeafe;
            color: #2563eb;
        }
        .done {
            background: #d1fae5;
            color: #059669;
        }
        .no-status {
            background: #e5e7eb;
            color: #6b7280;
        }
        .btn-danger {
            background: #ef4444;
            color: #fff;
            padding: 6px 10px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
        }
        .btn-info {
            background: #3b82f6;
            color: #fff;
            padding: 6px 10px;
            border: none;
            border-radius: 4px;
            margin-left: 6px;
            cursor: pointer;
        }

    </style>
    <body>
        <%
            Project currentProject = (Project) request.getAttribute("currentProject");

            @SuppressWarnings(
                    
            
            "unchecked")
            List<Sprint> sprints = (List<Sprint>) request.getAttribute("sprints");

            if (sprints == null)
                sprints = new java.util.ArrayList<>();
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
                <a href="<%= request.getContextPath()%>/dashboard" class="nav-item">Project</a>
                <a href="<%= request.getContextPath()%>/sprint" class="nav-item active">Sprint</a>
                <a href="<%= request.getContextPath()%>/backlog" class="nav-item">Backlog</a>
            </div>
        </div>

        <!-- Main Content -->
        <div class="main-content">
            <div class="page-header">
                <h1>Sprint Management</h1>
                <% if (currentProject != null) {%>
                <p style="color: #666; font-size: 14px; margin-top: 5px;">
                    Project: <%= currentProject.getProjectName()%>
                </p>
                <% } %>
            </div>

            <!-- Add Sprint Button -->
            <div style="margin-bottom: 20px;">
                <button class="btn-primary" onclick="openAddSprintModal()" style="background: #4CAF50; color: white; padding: 10px 20px; border: none; border-radius: 5px; cursor: pointer;">
                    + Add New Sprint
                </button>
            </div>

            <div class="card">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>No</th>
                            <th>Task Title</th>
                            <th>Deadline</th>
                            <th>Assigned To</th>
                            <th>Status</th>
                            <th>Priority</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            if (sprints.isEmpty()) {
                        %>
                        <tr>
                            <td colspan="7" style="text-align: center; padding: 30px; color: #999;">
                                No sprints available. Click "Add New Sprint" to create one.
                            </td>
                        </tr>
                        <%
                        } else {
                            int globalTaskNumber = 0;
                            for (Sprint sprint : sprints) {
                                List<Task> tasks = sprint.getTasks();

                                // Determine sprint status badge color
                                String statusClass = "";
                                if ("ACTIVE".equals(sprint.getStatus())) {
                                    statusClass = "in-progress";
                                } else if ("COMPLETED".equals(sprint.getStatus())) {
                                    statusClass = "done";
                                } else {
                                    statusClass = "todo";
                                }
                        %>
                        <!-- Sprint Header -->
                        <tr class="sprint-header">
                            <td colspan="7">
                                <div style="display: flex; justify-content: space-between; align-items: center;">
                                    <div>
                                        <strong><%= sprint.getSprintName()%></strong> 
                                        | Start: <%= sprint.getStartDate()%> 
                                        | End: <%= sprint.getEndDate()%>
                                        | <span class="status-badge <%= statusClass%>"><%= sprint.getStatus()%></span>
                                        | Tasks: <%= tasks.size()%> 
                                        | Progress: <%= String.format("%.0f", sprint.getProgressPercentage())%>%
                                    </div>
                                    <div>
                                        <% if ("PLANNING".equals(sprint.getStatus())) {%>
                                        <button class="btn-success" onclick="activateSprint(<%= sprint.getId()%>)" style="background: #4CAF50; color: white; padding: 5px 10px; border: none; border-radius: 3px; cursor: pointer; margin-right: 5px;">
                                            Activate
                                        </button>
                                        <% } %>
                                        <% if ("ACTIVE".equals(sprint.getStatus())) {%>
                                        <button class="btn-warning" onclick="completeSprint(<%= sprint.getId()%>)" style="background: #ff9800; color: white; padding: 5px 10px; border: none; border-radius: 3px; cursor: pointer; margin-right: 5px;">
                                            Complete
                                        </button>
                                        <% }%>
                                        <button class="btn-info" onclick="editSprint(<%= sprint.getId()%>, '<%= sprint.getSprintName().replace("'", "\\'")%>', '<%= sprint.getStartDate()%>', '<%= sprint.getEndDate()%>', '<%= sprint.getStatus()%>')" style="background: #2196F3; color: white; padding: 5px 10px; border: none; border-radius: 3px; cursor: pointer; margin-right: 5px;">
                                            Edit
                                        </button>
                                        <button class="btn-danger" onclick="deleteSprint(<%= sprint.getId()%>)" style="background: #f44336; color: white; padding: 5px 10px; border: none; border-radius: 3px; cursor: pointer;">
                                            Delete
                                        </button>
                                    </div>
                                </div>
                            </td>
                        </tr>

                        <%
                            if (tasks.isEmpty()) {
                        %>
                        <tr>
                            <td colspan="7" style="text-align: center; padding: 15px; color: #999; font-style: italic;">
                                No tasks in this sprint. Add tasks from backlog.
                            </td>
                        </tr>
                        <%
                        } else {
                            for (Task task : tasks) {
                                globalTaskNumber++;

                                // Determine task status badge
                                String taskStatusClass = "";
                                switch (task.getStatus().name()) {
                                    case "TODO":
                                        taskStatusClass = "todo";
                                        break;
                                    case "IN_PROGRESS":
                                        taskStatusClass = "in-progress";
                                        break;
                                    case "DONE":
                                        taskStatusClass = "done";
                                        break;
                                    default:
                                        taskStatusClass = "todo";
                                }

                                // Priority color
                                String priorityColor = task.getPriority() == 1 ? "#ff6b6b"
                                        : task.getPriority() == 2 ? "#ffa500" : "#4caf50";
                        %>
                        <tr>
                            <td><%= globalTaskNumber%></td>
                            <td><%= task.getTitle()%></td>
                            <td><%= task.getDeadline()%></td>
                            <td><%= task.getAssignedTo() != null && !task.getAssignedTo().isEmpty() ? task.getAssignedTo() : "Not Assigned"%></td>
                            <td>
                                <span class="status-badge <%= taskStatusClass%>"><%= task.getStatus().name()%></span>
                            </td>
                            <td>
                                <span style="background: <%= priorityColor%>; color: white; padding: 3px 8px; border-radius: 3px; font-size: 11px; font-weight: bold;">
                                    P<%= task.getPriority()%>
                                </span>
                            </td>
                            <td>
                                <button class="btn-danger" onclick="removeTaskFromSprint(<%= task.getId()%>)" style="background: #f44336; color: white; padding: 5px 10px; border: none; border-radius: 3px; cursor: pointer; margin-right: 5px;">
                                    Remove Task
                                </button>
                                <button class="btn-info" onclick="updateTaskStatus(<%= task.getId()%>, '<%= task.getStatus()%>')" style="background: #2196F3; color: white; padding: 5px 10px; border: none; border-radius: 3px; cursor: pointer;">
                                    Update Status
                                </button>
                            </td>
                        </tr>
                        <%
                                }
                            }
                        %>
                        <%
                                }
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- Modal: Add/Edit Sprint -->
        <div id="sprintModal" class="modal" style="display:none; position: fixed; z-index: 1000; left: 0; top: 0; width: 100%; height: 100%; overflow: auto; background-color: rgba(0,0,0,0.4);">
            <div class="modal-content" style="background-color: #fefefe; margin: 5% auto; padding: 20px; border: 1px solid #888; width: 50%; border-radius: 10px;">
                <h2 id="sprintModalTitle">Add New Sprint</h2>

                <form id="sprintForm" method="POST" action="<%= request.getContextPath()%>/sprint">
                    <input type="hidden" id="sprintAction" name="action" value="create">
                    <input type="hidden" id="sprintId" name="sprintId" value="">
                    <input type="hidden" name="projectId" value="<%= currentProject != null ? currentProject.getId() : 1%>">

                    <label>Sprint Name</label>
                    <input type="text" id="sprintName" name="sprintName" placeholder="e.g., Sprint 3 - January" required style="width: 100%; padding: 8px; margin: 10px 0; border: 1px solid #ddd; border-radius: 4px;">

                    <label>Start Date</label>
                    <input type="date" id="sprintStartDate" name="startDate" required style="width: 100%; padding: 8px; margin: 10px 0; border: 1px solid #ddd; border-radius: 4px;">

                    <label>End Date</label>
                    <input type="date" id="sprintEndDate" name="endDate" required style="width: 100%; padding: 8px; margin: 10px 0; border: 1px solid #ddd; border-radius: 4px;">

                    <label>Status</label>
                    <select id="sprintStatus" name="status" style="width: 100%; padding: 8px; margin: 10px 0; border: 1px solid #ddd; border-radius: 4px;">
                        <option value="PLANNING">PLANNING</option>
                        <option value="ACTIVE">ACTIVE</option>
                        <option value="COMPLETED">COMPLETED</option>
                    </select>

                    <div style="margin-top: 20px;">
                        <button type="submit" id="sprintSaveBtn" style="background: #4CAF50; color: white; padding: 10px 20px; border: none; border-radius: 5px; cursor: pointer; margin-right: 10px;">
                            Save Sprint
                        </button>
                        <button type="button" onclick="closeSprintModal()" style="background: #999; color: white; padding: 10px 20px; border: none; border-radius: 5px; cursor: pointer;">
                            Cancel
                        </button>
                    </div>
                </form>
            </div>
        </div>

        <!-- Modal: Update Task Status -->
        <div id="statusModal" class="modal" style="display:none; position: fixed; z-index: 1000; left: 0; top: 0; width: 100%; height: 100%; overflow: auto; background-color: rgba(0,0,0,0.4);">
            <div class="modal-content" style="background-color: #fefefe; margin: 15% auto; padding: 20px; border: 1px solid #888; width: 30%; border-radius: 10px;">
                <h2>Update Task Status</h2>

                <form id="statusForm" method="POST" action="<%= request.getContextPath()%>/task">
                    <input type="hidden" name="action" value="updateStatus">
                    <input type="hidden" id="statusTaskId" name="taskId" value="">
                    <input type="hidden" name="redirect" value="/sprint">

                    <label>New Status</label>
                    <select id="newTaskStatus" name="status" style="width: 100%; padding: 8px; margin: 10px 0; border: 1px solid #ddd; border-radius: 4px;">
                        <option value="TODO">TODO</option>
                        <option value="IN_PROGRESS">IN_PROGRESS</option>
                        <option value="DONE">DONE</option>
                        <option value="NO_STATUS">NO_STATUS</option>
                    </select>

                    <div style="margin-top: 20px;">
                        <button type="submit" style="background: #2196F3; color: white; padding: 10px 20px; border: none; border-radius: 5px; cursor: pointer; margin-right: 10px;">
                            Update
                        </button>
                        <button type="button" onclick="closeStatusModal()" style="background: #999; color: white; padding: 10px 20px; border: none; border-radius: 5px; cursor: pointer;">
                            Cancel
                        </button>
                    </div>
                </form>
            </div>
        </div>

        <script>
            // Sprint Modal Functions
            function openAddSprintModal() {
                document.getElementById("sprintModalTitle").innerText = "Add New Sprint";
                document.getElementById("sprintAction").value = "create";
                document.getElementById("sprintSaveBtn").innerText = "Create Sprint";
                document.getElementById("sprintId").value = "";
                document.getElementById("sprintName").value = "";
                document.getElementById("sprintStartDate").value = "";
                document.getElementById("sprintEndDate").value = "";
                document.getElementById("sprintStatus").value = "PLANNING";
                document.getElementById("sprintModal").style.display = "block";
            }

            function editSprint(id, name, startDate, endDate, status) {
                document.getElementById("sprintModalTitle").innerText = "Edit Sprint";
                document.getElementById("sprintAction").value = "update";
                document.getElementById("sprintSaveBtn").innerText = "Update Sprint";
                document.getElementById("sprintId").value = id;
                document.getElementById("sprintName").value = name;
                document.getElementById("sprintStartDate").value = startDate;
                document.getElementById("sprintEndDate").value = endDate;
                document.getElementById("sprintStatus").value = status;
                document.getElementById("sprintModal").style.display = "block";
            }

            function closeSprintModal() {
                document.getElementById("sprintModal").style.display = "none";
            }

            function deleteSprint(sprintId) {
                if (confirm("Are you sure you want to delete this sprint? All tasks will be moved back to backlog.")) {
                    const form = document.createElement('form');
                    form.method = 'POST';
                    form.action = '<%= request.getContextPath()%>/sprint';

                    const actionInput = document.createElement('input');
                    actionInput.type = 'hidden';
                    actionInput.name = 'action';
                    actionInput.value = 'delete';

                    const idInput = document.createElement('input');
                    idInput.type = 'hidden';
                    idInput.name = 'sprintId';
                    idInput.value = sprintId;

                    form.appendChild(actionInput);
                    form.appendChild(idInput);
                    document.body.appendChild(form);
                    form.submit();
                }
            }

            function activateSprint(sprintId) {
                if (confirm("Activate this sprint?")) {
                    const form = document.createElement('form');
                    form.method = 'POST';
                    form.action = '<%= request.getContextPath()%>/sprint';

                    const actionInput = document.createElement('input');
                    actionInput.type = 'hidden';
                    actionInput.name = 'action';
                    actionInput.value = 'activate';

                    const idInput = document.createElement('input');
                    idInput.type = 'hidden';
                    idInput.name = 'sprintId';
                    idInput.value = sprintId;

                    form.appendChild(actionInput);
                    form.appendChild(idInput);
                    document.body.appendChild(form);
                    form.submit();
                }
            }

            function completeSprint(sprintId) {
                if (confirm("Mark this sprint as completed?")) {
                    const form = document.createElement('form');
                    form.method = 'POST';
                    form.action = '<%= request.getContextPath()%>/sprint';

                    const actionInput = document.createElement('input');
                    actionInput.type = 'hidden';
                    actionInput.name = 'action';
                    actionInput.value = 'complete';

                    const idInput = document.createElement('input');
                    idInput.type = 'hidden';
                    idInput.name = 'sprintId';
                    idInput.value = sprintId;

                    form.appendChild(actionInput);
                    form.appendChild(idInput);
                    document.body.appendChild(form);
                    form.submit();
                }
            }

            // Task Status Modal Functions
            function updateTaskStatus(taskId, currentStatus) {
                document.getElementById("statusTaskId").value = taskId;
                document.getElementById("newTaskStatus").value = currentStatus;
                document.getElementById("statusModal").style.display = "block";
            }

            function closeStatusModal() {
                document.getElementById("statusModal").style.display = "none";
            }

            function removeTaskFromSprint(taskId) {
                if (confirm("Remove this task from sprint? It will be moved back to backlog.")) {
                    const form = document.createElement('form');
                    form.method = 'POST';
                    form.action = '<%= request.getContextPath()%>/task';

                    const actionInput = document.createElement('input');
                    actionInput.type = 'hidden';
                    actionInput.name = 'action';
                    actionInput.value = 'update';

                    const idInput = document.createElement('input');
                    idInput.type = 'hidden';
                    idInput.name = 'taskId';
                    idInput.value = taskId;

                    const sprintInput = document.createElement('input');
                    sprintInput.type = 'hidden';
                    sprintInput.name = 'sprintId';
                    sprintInput.value = '';

                    const redirectInput = document.createElement('input');
                    redirectInput.type = 'hidden';
                    redirectInput.name = 'redirect';
                    redirectInput.value = '/sprint';

                    form.appendChild(actionInput);
                    form.appendChild(idInput);
                    form.appendChild(sprintInput);
                    form.appendChild(redirectInput);
                    document.body.appendChild(form);
                    form.submit();
                }
            }

            // Close modals when clicking outside
            window.onclick = function (event) {
                const sprintModal = document.getElementById("sprintModal");
                const statusModal = document.getElementById("statusModal");
                if (event.target == sprintModal) {
                    closeSprintModal();
                }
                if (event.target == statusModal) {
                    closeStatusModal();
                }
            }
        </script>
    </body>
</html>