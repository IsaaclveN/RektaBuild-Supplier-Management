<!DOCTYPE html>
<html>
<head>
    <title>Purchase Order Follow-ups - ${order.orderNumber}</title>
    <meta name="layout" content="main"/>
    <style>
        :root {
            --navy-deep: #0B1728;
            --accent: #0D9488;
            --accent-light: #14B8A6;
            --bg-app: #F4F7FA;
            --bg-surface: #FFFFFF;
            --border-color: #E2E8F0;
            --text-primary: #172B40;
            --text-secondary: #64748B;
            --text-muted: #64748B;
            --badge-green-bg: #ECFDF5;
            --badge-green-text: #047857;
            --badge-amber-bg: #FFFBEB;
            --badge-amber-text: #B45309;
            --badge-red-bg: #FEF2F2;
            --badge-red-text: #B91C1C;
            --badge-teal-bg: #F0FDFA;
            --badge-teal-text: #0F766E;
            --shadow-sm: 0 2px 8px -2px rgba(11, 23, 40, 0.07), 0 1px 3px -1px rgba(11, 23, 40, 0.04);
            --radius-md: 8px;
        }

        body {
            background-color: var(--bg-app);
            font-family: "Inter", -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
        }

        .page-header {
            background: var(--bg-surface);
            padding: 24px;
            border-radius: var(--radius-md);
            box-shadow: var(--shadow-sm);
            margin-bottom: 24px;
        }

        .page-title {
            font-size: 24px;
            font-weight: 600;
            color: var(--text-primary);
            margin: 0 0 8px 0;
        }

        .page-subtitle {
            color: var(--text-secondary);
            font-size: 14px;
            margin: 0;
        }

        .info-card {
            background: var(--bg-surface);
            padding: 20px;
            border-radius: var(--radius-md);
            box-shadow: var(--shadow-sm);
            margin-bottom: 24px;
        }

        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 16px;
        }

        .info-item {
            display: flex;
            flex-direction: column;
            gap: 4px;
        }

        .info-label {
            font-size: 12px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .info-value {
            font-size: 14px;
            font-weight: 500;
            color: var(--text-primary);
        }

        .card {
            background: var(--bg-surface);
            border-radius: var(--radius-md);
            box-shadow: var(--shadow-sm);
            overflow: hidden;
        }

        .table-toolbar {
            padding: 16px 20px;
            border-bottom: 1px solid var(--border-color);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .table-wrap {
            overflow-x: auto;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
        }

        .data-table th {
            padding: 12px 16px;
            text-align: left;
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            background: var(--bg-app);
            border-bottom: 1px solid var(--border-color);
        }

        .data-table td {
            padding: 16px;
            font-size: 14px;
            color: var(--text-primary);
            border-bottom: 1px solid var(--border-color);
        }

        .data-table tr:hover {
            background: #F8FAFC;
        }

        .badge {
            display: inline-flex;
            align-items: center;
            padding: 4px 12px;
            border-radius: 9999px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .badge-pending {
            background: var(--badge-amber-bg);
            color: var(--badge-amber-text);
            border: 1px solid #FDE68A;
        }

        .badge-completed {
            background: var(--badge-green-bg);
            color: var(--badge-green-text);
            border: 1px solid #A7F3D0;
        }

        .badge-deferred {
            background: var(--badge-teal-bg);
            color: var(--badge-teal-text);
            border: 1px solid #99F6E4;
        }

        .badge-cancelled {
            background: var(--badge-red-bg);
            color: var(--badge-red-text);
            border: 1px solid #FECACA;
        }

        .btn {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 8px 16px;
            border-radius: var(--radius-md);
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.2s;
            text-decoration: none;
            border: none;
        }

        .btn-primary {
            background: var(--accent);
            color: white;
        }

        .btn-primary:hover {
            background: var(--accent-light);
        }

        .btn-secondary {
            background: var(--bg-surface);
            color: var(--text-primary);
            border: 1px solid var(--border-color);
        }

        .btn-secondary:hover {
            background: var(--bg-app);
        }

        .btn-sm {
            padding: 6px 12px;
            font-size: 12px;
        }

        .action-buttons {
            display: flex;
            gap: 12px;
            margin-top: 24px;
        }

        .empty-state {
            text-align: center;
            padding: 48px 20px;
        }

        .empty-state-title {
            font-size: 18px;
            font-weight: 600;
            color: var(--text-primary);
            margin-bottom: 8px;
        }

        .empty-state-desc {
            color: var(--text-secondary);
            font-size: 14px;
        }

        .pagination-bar {
            padding: 16px 20px;
            border-top: 1px solid var(--border-color);
            display: flex;
            justify-content: center;
        }
    </style>
</head>
<body>
    <div class="page-header">
        <h1 class="page-title">Follow-ups for PO: ${order.orderNumber}</h1>
        <p class="page-subtitle">Track and manage follow-up activities for this purchase order</p>
    </div>

    <div class="info-card">
        <div class="info-grid">
            <div class="info-item">
                <span class="info-label">Order</span>
                <span class="info-value">${order.name}</span>
            </div>
            <div class="info-item">
                <span class="info-label">Supplier</span>
                <span class="info-value">${order.origin?.organization?.name}</span>
            </div>
            <div class="info-item">
                <span class="info-label">Status</span>
                <span class="info-value">${order.status}</span>
            </div>
            <div class="info-item">
                <span class="info-label">Expected Delivery</span>
                <span class="info-value"><g:formatDate format="MM/dd/yyyy" date="${order.expectedDeliveryDate}"/></span>
            </div>
        </div>
    </div>

    <div class="card">
        <div class="table-toolbar">
            <div>
                <g:if test="${followUps}">
                    <span style="color: var(--text-secondary); font-size: 14px;">
                        ${followUpsTotal} follow-up${followUpsTotal != 1 ? 's' : ''} recorded
                    </span>
                </g:if>
            </div>
            <g:link controller="purchaseOrderFollowUp" action="create" orderId="${order.id}" class="btn btn-primary">
                + Add Follow-up
            </g:link>
        </div>

        <div class="table-wrap">
            <g:if test="${followUps}">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Follow-up Date</th>
                            <th>Next Follow-up</th>
                            <th>Notes</th>
                            <th>Status</th>
                            <th>Followed By</th>
                            <th class="text-right">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <g:each var="followUp" in="${followUps}">
                            <tr>
                                <td><g:formatDate format="MM/dd/yyyy" date="${followUp.followUpDate}"/></td>
                                <td><g:formatDate format="MM/dd/yyyy" date="${followUp.nextFollowUpDate}"/></td>
                                <td style="max-width: 300px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;" title="${followUp.notes}">
                                    ${followUp.notes ?: '-'}
                                </td>
                                <td>
                                    <span class="badge badge-${followUp.status?.toString()?.toLowerCase()}">
                                        ${followUp.status}
                                    </span>
                                </td>
                                <td>${followUp.followedBy?.name ?: '-'}</td>
                                <td class="text-right">
                                    <g:if test="${followUp.status == org.pih.warehouse.order.FollowUpStatus.PENDING}">
                                        <g:link controller="purchaseOrderFollowUp" action="complete" id="${followUp.id}" class="btn btn-secondary btn-sm">Complete</g:link>
                                        <g:link controller="purchaseOrderFollowUp" action="defer" id="${followUp.id}" class="btn btn-secondary btn-sm">Defer</g:link>
                                    </g:if>
                                    <g:link controller="purchaseOrderFollowUp" action="edit" id="${followUp.id}" class="btn btn-secondary btn-sm">Edit</g:link>
                                    <g:link controller="purchaseOrderFollowUp" action="delete" id="${followUp.id}" class="btn btn-secondary btn-sm" onclick="return confirm('Are you sure you want to delete this follow-up?')">Delete</g:link>
                                </td>
                            </tr>
                        </g:each>
                    </tbody>
                </table>
            </g:if>
            <g:else>
                <div class="empty-state">
                    <div class="empty-state-title">No follow-ups yet</div>
                    <div class="empty-state-desc">Add your first follow-up to start tracking this purchase order.</div>
                </div>
            </g:else>
        </div>

        <g:if test="${followUpsTotal > params.max}">
            <div class="pagination-bar">
                <g:paginate total="${followUpsTotal}" params="${params}"/>
            </div>
        </g:if>
    </div>

    <div class="action-buttons">
        <g:link controller="order" action="show" id="${order.id}" class="btn btn-secondary">
            ← Back to PO
        </g:link>
    </div>
</body>
</html>
