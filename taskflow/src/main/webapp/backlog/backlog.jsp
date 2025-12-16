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
        <title>TaskFlow - Backlog</title>
        <link rel="stylesheet" href="<%= request.getContextPath()%>/public/style/app.css">
        <link rel="stylesheet" href="<%= request.getContextPath()%>/public/css/project.css">
    </head>
    <style>
        .backlog-table-container {
            background: #fff;
            border-radius: 8px;
            padding: 24px;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
            margin-top: 24px;
        }

        .backlog-table {
            width: 100%;
            border-collapse: collapse;
        }

        .backlog-table thead {
            background-color: #f9fafb;
        }

        .backlog-table th {
            padding: 12px 16px;
            text-align: left;
            font-size: 14px;
            font-weight: 600;
            color: #374151;
            border-bottom: 2px solid #e5e7eb;
        }

        .backlog-table td {
            padding: 16px;
            font-size: 14px;
            color: #6b7280;
            border-bottom: 1px solid #f3f4f6;
        }

        .backlog-table tbody tr:hover {
            background-color: #f9fafb;
        }

        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 500;
        }

        .status-badge.todo {
            background: #fef3c7;
            color: #d97706;
        }

        .status-badge.in-progress {
            background: #dbeafe;
            color: #2563eb;
        }

        .status-badge.done {
            background: #d1fae5;
            color: #059669;
        }

        .status-badge.no-status {
            background: #f3f4f6;
            color: #6b7280;
        }

        .btn-remove {
            padding: 6px 12px;
            background: #ef4444;
            color: #fff;
            border: none;
            border-radius: 4px;
            font-size: 13px;
            cursor: pointer;
            margin-right: 8px;
        }

        .btn-remove:hover {
            background: #dc2626;
        }

        .btn-move {
            padding: 6px 12px;
            background: #10b981;
            color: #fff;
            border: none;
            border-radius: 4px;
            font-size: 13px;
            cursor: pointer;
        }

        .btn-move:hover {
            background: #059669;
        }

        /* Modal Styles */
        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0, 0, 0, 0.5);
        }

        .modal-content {
            background-color: #fff;
            margin: 10% auto;
            border-radius: 8px;
            width: 90%;
            max-width: 500px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
        }

        .modal-header {
            padding: 20px 24px;
            border-bottom: 1px solid #e5e7eb;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .modal-header h2 {
            font-size: 18px;
            font-weight: 600;
            color: #111827;
            margin: 0;
        }

        .close {
            color: #9ca3af;
            font-size: 28px;
            font-weight: bold;
            cursor: pointer;
            line-height: 1;
        }

        .close:hover {
            color: #374151;
        }

        .modal-body {
            padding: 24px;
        }

        .modal-body p {
            margin-bottom: 16px;
            font-size: 14px;
            color: #6b7280;
        }

        .sprint-select {
            width: 100%;
            padding: 10px 12px;
            border: 1px solid #e5e7eb;
            border-radius: 6px;
            font-size: 14px;
            color: #374151;
            background-color: #fff;
        }

        .sprint-select:focus {
            outline: none;
            border-color: #10b981;
            box-shadow: 0 0 0 3px rgba(16, 185, 129, 0.1);
        }

        .modal-footer {
            padding: 16px 24px;
            border-top: 1px solid #e5e7eb;
            display: flex;
            justify-content: flex-end;
            gap: 12px;
        }

        .btn-cancel {
            padding: 8px 16px;
            background: #fff;
            color: #374151;
            border: 1px solid #e5e7eb;
            border-radius: 6px;
            font-size: 14px;
            cursor: pointer;
        }

        .btn-cancel:hover {
            background: #f9fafb;
        }

        .btn-confirm {
            padding: 8px 16px;
            background: #10b981;
            color: #fff;
            border: none;
            border-radius: 6px;
            font-size: 14px;
            cursor: pointer;
        }

        .btn-confirm:hover {
            background: #059669;
        }
    </style>
    <body>
        <%
            Project currentProject = (Project) request.getAttribute("currentProject");

            @SuppressWarnings(
            
            "unchecked")
            List<Task> backlogTasks = (List<Task>) request.getAttribute("backlogTasks");

            @SuppressWarnings(
            
            "unchecked")
            List<Sprint> sprints = (List<Sprint>) request.getAttribute("sprints");

            if (backlogTasks == null) {
                backlogTasks = new java.util.ArrayList<>();
            }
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
                <a href="<%= request.getContextPath()%>/sprint" class="nav-item">Sprint</a>
                <a href="<%= request.getContextPath()%>/backlog" class="nav-item active">Backlog</a>
            </div>
        </div>

        <!-- Main Content -->
        <div class="main-content">

            <!-- Content Area -->
            <div class="content-area">
                <div class="page-header">
                    <h1>Product Backlog</h1>
                    <% if (currentProject != null) {%>
                    <p style="color: #666; font-size: 14px; margin-top: 5px;">
                        Project: <%= currentProject.getProjectName()%> | 
                        Total Backlog Tasks: <%= backlogTasks.size()%>
                    </p>
                    <% } %>
                </div>

                <div class="toolbar">
                    <div class="toolbar-right">
                        <button class="add-board-btn" onclick="openAddTaskModal()">+ Add Task to Backlog</button>
                    </div>
                </div>

                <!-- Backlog Table -->
                <div class="backlog-table-container">
                    <table class="backlog-table">
                        <thead>
                            <tr>
                                <th>No</th>
                                <th>Title</th>
                                <th>Deadline</th>
                                <th>Assigned To</th>
                                <th>Status</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                if (backlogTasks.isEmpty()) {
                            %>
                            <tr>
                                <td colspan="6" style="text-align: center; padding: 30px; color: #999;">
                                    No tasks in backlog. Click "Add Task to Backlog" to create one.
                                </td>
                            </tr>
                            <%
                            } else {
                                int taskNumber = 1;
                                for (Task task : backlogTasks) {
                                    // Determine status class
                                    String statusClass = "";
                                    switch (task.getStatus().name()) {
                                        case "TODO":
                                            statusClass = "todo";
                                            break;
                                        case "IN_PROGRESS":
                                            statusClass = "in-progress";
                                            break;
                                        case "DONE":
                                            statusClass = "done";
                                            break;
                                        case "NO_STATUS":
                                        default:
                                            statusClass = "no-status";
                                            break;
                                    }
                            %>
                            <tr data-task-id="<%= task.getId()%>">
                                <td><%= taskNumber++%></td>
                                <td><%= task.getTitle()%></td>
                                <td><%= task.getDeadline()%></td>
                                <td><%= task.getAssignedTo() != null && !task.getAssignedTo().isEmpty() ? task.getAssignedTo() : "Not Assigned"%></td>
                                <td>
                                    <span class="status-badge <%= statusClass%>"><%= task.getStatus().name()%></span>
                                </td>
                                <td>
                                    <button class="btn-remove" onclick="removeTask(<%= task.getId()%>)">Remove</button>
                                    <button class="btn-move" onclick="openMoveModal(<%= task.getId()%>, '<%= task.getTitle().replace("'", "\\'")%>')">Move to Sprint</button>
                                </td>
                            </tr>
                            <%
                                    }
                                }
                            %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Modal untuk Add Task -->
        <div id="addTaskModal" class="modal" style="display: none;">
            <div class="modal-content">
                <div class="modal-header">
                    <h2>Add Task to Backlog</h2>
                    <span class="close" onclick="closeAddTaskModal()">&times;</span>
                </div>
                <form method="POST" action="<%= request.getContextPath()%>/backlog">
                    <input type="hidden" name="action" value="create">
                    <input type="hidden" name="projectId" value="<%= currentProject != null ? currentProject.getId() : 1%>">

                    <div class="modal-body">
                        <div style="margin-bottom: 15px;">
                            <label style="display: block; margin-bottom: 5px; font-weight: bold;">Title</label>
                            <input type="text" name="title" required style="width: 100%; padding: 8px; border: 1px solid #ddd; border-radius: 4px;">
                        </div>

                        <div style="margin-bottom: 15px;">
                            <label style="display: block; margin-bottom: 5px; font-weight: bold;">Description</label>
                            <textarea name="description" required style="width: 100%; padding: 8px; border: 1px solid #ddd; border-radius: 4px; min-height: 80px;"></textarea>
                        </div>

                        <div style="margin-bottom: 15px;">
                            <label style="display: block; margin-bottom: 5px; font-weight: bold;">Deadline</label>
                            <input type="date" name="deadline" required style="width: 100%; padding: 8px; border: 1px solid #ddd; border-radius: 4px;">
                        </div>

                        <div style="margin-bottom: 15px;">
                            <label style="display: block; margin-bottom: 5px; font-weight: bold;">Assigned To</label>
                            <input type="text" name="assignedTo" placeholder="e.g., John Doe" required style="width: 100%; padding: 8px; border: 1px solid #ddd; border-radius: 4px;">
                        </div>

                        <div style="margin-bottom: 15px;">
                            <label style="display: block; margin-bottom: 5px; font-weight: bold;">Priority</label>
                            <select name="priority" style="width: 100%; padding: 8px; border: 1px solid #ddd; border-radius: 4px;">
                                <option value="1">High (P1)</option>
                                <option value="2" selected>Medium (P2)</option>
                                <option value="3">Low (P3)</option>
                            </select>
                        </div>
                    </div>

                    <div class="modal-footer">
                        <button type="button" class="btn-cancel" onclick="closeAddTaskModal()">Cancel</button>
                        <button type="submit" class="btn-confirm">Add Task</button>
                    </div>
                </form>
            </div>
        </div>

        <!-- Modal untuk Move to Sprint -->
        <div id="sprintModal" class="modal">
            <div class="modal-content">
                <div class="modal-header">
                    <h2>Move Task to Sprint</h2>
                    <span class="close" onclick="closeMoveModal()">&times;</span>
                </div>
                <form id="moveTaskForm" method="POST" action="<%= request.getContextPath()%>/backlog">
                    <input type="hidden" name="action" value="moveToSprint">
                    <input type="hidden" id="moveTaskId" name="taskId" value="">

                    <div class="modal-body">
                        <p id="moveTaskTitle" style="margin-bottom: 15px; color: #666;"></p>
                        <p style="margin-bottom: 10px;">Select sprint to move the task:</p>
                        <select id="sprintSelect" name="sprintId" class="sprint-select" required style="width: 100%; padding: 8px; border: 1px solid #ddd; border-radius: 4px;">
                            <option value="">-- Select Sprint --</option>
                            <%
                                boolean hasAvailableSprints = false;

                                for (Sprint sprint : sprints) {
                                    // Only show PLANNING and ACTIVE sprints
                                    if ("PLANNING".equals(sprint.getStatus()) || "ACTIVE".equals(sprint.getStatus())) {
                                        hasAvailableSprints = true;
                            %>
                            <option value="<%= sprint.getId()%>">
                                <%= sprint.getSprintName()%> 
                                (<%= sprint.getStartDate()%> - <%= sprint.getEndDate()%>) 
                                [<%= sprint.getStatus()%>]
                            </option>
                            <%
                                    }
                                }

                                if (!hasAvailableSprints) {
                            %>
                            <option value="" disabled>No available sprints. Create a sprint first.</option>
                            <%
                                }
                            %>
                        </select>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn-cancel" onclick="closeMoveModal()">Cancel</button>
                        <button type="submit" class="btn-confirm">Move Task</button>
                    </div>
                </form>
            </div>
        </div>

        <script>
            // Get modal elements
            const sprintModal = document.getElementById('sprintModal');
            const addTaskModal = document.getElementById('addTaskModal');

            // Add Task Modal Functions
            function openAddTaskModal() {
                addTaskModal.style.display = 'block';
            }

            function closeAddTaskModal() {
                addTaskModal.style.display = 'none';
            }

            // Move to Sprint Modal Functions
            function openMoveModal(taskId, taskTitle) {
                document.getElementById('moveTaskId').value = taskId;
                document.getElementById('moveTaskTitle').textContent = 'Task: ' + taskTitle;
                document.getElementById('sprintSelect').value = '';
                sprintModal.style.display = 'block';
            }

            function closeMoveModal() {
                sprintModal.style.display = 'none';
            }

            // Remove task function
            function removeTask(taskId) {
                if (confirm('Are you sure you want to remove this task from backlog?')) {
                    const form = document.createElement('form');
                    form.method = 'POST';
                    form.action = '<%= request.getContextPath()%>/backlog';

                    const actionInput = document.createElement('input');
                    actionInput.type = 'hidden';
                    actionInput.name = 'action';
                    actionInput.value = 'delete';

                    const idInput = document.createElement('input');
                    idInput.type = 'hidden';
                    idInput.name = 'taskId';
                    idInput.value = taskId;

                    form.appendChild(actionInput);
                    form.appendChild(idInput);
                    document.body.appendChild(form);
                    form.submit();
                }
            }

            // Close modal when clicking outside
            window.addEventListener('click', function (event) {
                if (event.target === sprintModal) {
                    closeMoveModal();
                }
                if (event.target === addTaskModal) {
                    closeAddTaskModal();
                }
            });

            // Validate sprint selection before submit
            document.getElementById('moveTaskForm').addEventListener('submit', function (e) {
                const sprintSelect = document.getElementById('sprintSelect');
                if (!sprintSelect.value) {
                    e.preventDefault();
                    alert('Please select a sprint');
                    return false;
                }
            });
        </script>
    </body>
</html>