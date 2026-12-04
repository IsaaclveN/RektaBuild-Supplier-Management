<!DOCTYPE html>
<html>
<head>
    <title>Add Follow-up - PO ${order.orderNumber}</title>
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

        .form-card {
            background: var(--bg-surface);
            padding: 32px;
            border-radius: var(--radius-md);
            box-shadow: var(--shadow-sm);
            max-width: 600px;
            margin: 0 auto;
        }

        .form-group {
            margin-bottom: 24px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-size: 14px;
            font-weight: 500;
            color: var(--text-primary);
        }

        .form-group label .required {
            color: #DC2626;
        }

        .form-control {
            width: 100%;
            padding: 10px 14px;
            border: 1px solid var(--border-color);
            border-radius: var(--radius-md);
            font-size: 14px;
            color: var(--text-primary);
            background: var(--bg-surface);
            transition: border-color 0.2s, box-shadow 0.2s;
        }

        .form-control:focus {
            outline: none;
            border-color: var(--accent);
            box-shadow: 0 0 0 3px rgba(13, 148, 136, 0.1);
        }

        .form-control::placeholder {
            color: var(--text-muted);
        }

        textarea.form-control {
            min-height: 120px;
            resize: vertical;
        }

        select.form-control {
            cursor: pointer;
        }

        .error-message {
            color: #DC2626;
            font-size: 12px;
            margin-top: 6px;
            display: flex;
            align-items: center;
            gap: 4px;
        }

        .button-group {
            display: flex;
            gap: 12px;
            margin-top: 32px;
            padding-top: 24px;
            border-top: 1px solid var(--border-color);
        }

        .btn {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 10px 20px;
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
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(13, 148, 136, 0.3);
        }

        .btn-secondary {
            background: var(--bg-surface);
            color: var(--text-primary);
            border: 1px solid var(--border-color);
        }

        .btn-secondary:hover {
            background: var(--bg-app);
            border-color: var(--border-color);
        }

        .info-box {
            background: #F0FDFA;
            border: 1px solid #99F6E4;
            border-radius: var(--radius-md);
            padding: 16px;
            margin-bottom: 24px;
        }

        .info-box-title {
            font-size: 12px;
            font-weight: 600;
            color: #0F766E;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 8px;
        }

        .info-box-content {
            font-size: 14px;
            color: var(--text-primary);
        }
    </style>
</head>
<body>
    <div class="page-header">
        <h1 class="page-title">Add Follow-up</h1>
        <p class="page-subtitle">Record a follow-up for purchase order ${order.orderNumber}</p>
    </div>

    <div class="form-card">
        <div class="info-box">
            <div class="info-box-title">Order Information</div>
            <div class="info-box-content">
                <strong>PO:</strong> ${order.orderNumber}<br/>
                <strong>Name:</strong> ${order.name}<br/>
                <strong>Supplier:</strong> ${order.origin?.organization?.name}
            </div>
        </div>

        <g:form controller="purchaseOrderFollowUp" action="save" orderId="${order.id}">
            <div class="form-group">
                <label for="followUpDate">
                    Follow-up Date <span class="required">*</span>
                </label>
                <input type="text" id="followUpDate" name="followUpDate" class="form-control datepicker" required
                       placeholder="MM/DD/YYYY"
                       value="${followUp.followUpDate?.format('MM/dd/yyyy') ?: new Date().format('MM/dd/yyyy')}"/>
                <g:if test="${followUp.hasErrors('followUpDate')}">
                    <div class="error-message">${followUp.errors('followUpDate')}</div>
                </g:if>
            </div>

            <div class="form-group">
                <label for="nextFollowUpDate">Next Follow-up Date</label>
                <input type="text" id="nextFollowUpDate" name="nextFollowUpDate" class="form-control datepicker"
                       placeholder="MM/DD/YYYY"
                       value="${followUp.nextFollowUpDate?.format('MM/dd/yyyy')}"/>
                <small style="color: var(--text-muted); font-size: 12px;">Optional - when to follow up next</small>
            </div>

            <div class="form-group">
                <label for="notes">Notes</label>
                <textarea id="notes" name="notes" class="form-control" placeholder="Enter follow-up notes, discussion points, or action items...">${followUp.notes}</textarea>
                <g:if test="${followUp.hasErrors('notes')}">
                    <div class="error-message">${followUp.errors('notes')}</div>
                </g:if>
            </div>

            <div class="form-group">
                <label for="status">Status</label>
                <select id="status" name="status" class="form-control">
                    <option value="PENDING" ${followUp.status == org.pih.warehouse.order.FollowUpStatus.PENDING ? 'selected' : ''}>Pending - Follow-up needed</option>
                    <option value="COMPLETED" ${followUp.status == org.pih.warehouse.order.FollowUpStatus.COMPLETED ? 'selected' : ''}>Completed - Follow-up done</option>
                    <option value="DEFERRED" ${followUp.status == org.pih.warehouse.order.FollowUpStatus.DEFERRED ? 'selected' : ''}>Deferred - Postponed</option>
                    <option value="CANCELLED" ${followUp.status == org.pih.warehouse.order.FollowUpStatus.CANCELLED ? 'selected' : ''}>Cancelled - No longer needed</option>
                </select>
            </div>

            <div class="button-group">
                <button type="submit" class="btn btn-primary">Save Follow-up</button>
                <g:link controller="purchaseOrderFollowUp" action="list" orderId="${order.id}" class="btn btn-secondary">Cancel</g:link>
            </div>
        </g:form>
    </div>

    <script>
        $(document).ready(function() {
            $('.datepicker').datepicker({
                dateFormat: 'mm/dd/yy',
                changeMonth: true,
                changeYear: true,
                minDate: 0
            });
        });
    </script>
</body>
</html>
