<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
        <meta name="layout" content="custom" />
        <g:set var="entityName" value="${warehouse.message(code: 'purchaseOrderFollowUp.label', default: 'Purchase Order Follow-up')}" />
        <title><warehouse:message code="default.create.label" args="[entityName]" /></title>
    </head>
    <body>
        <div class="body">
            <g:if test="${flash.message}">
                <div class="message" role="status" aria-label="message">${flash.message}</div>
            </g:if>

            <div class="buttonBar">
                <g:form controller="purchaseOrderFollowUp" action="save" orderId="${order.id}">
                    <input type="submit" class="button" value="${warehouse.message(code: 'default.save.label')}" />
                </g:form>
                <g:link controller="purchaseOrderFollowUp" action="list" orderId="${order.id}" class="button">
                    <warehouse:message code="default.cancel.label"/>
                </g:link>
            </div>

            <div class="yui-gf">
                <div class="yui-u first">
                    <div class="box">
                        <h2>
                            <warehouse:message code="order.orderNumber.label"/>: ${order.orderNumber}
                        </h2>
                        <table>
                            <tbody>
                                <tr class="prop">
                                    <td valign="top" class="name">
                                        <label><warehouse:message code="default.name.label"/></label>
                                    </td>
                                    <td valign="top" class="value">
                                        ${order.name}
                                    </td>
                                </tr>
                                <tr class="prop">
                                    <td valign="top" class="name">
                                        <label><warehouse:message code="order.origin.label"/></label>
                                    </td>
                                    <td valign="top" class="value">
                                        ${order.origin?.organization?.name}
                                    </td>
                                </tr>
                                <tr class="prop">
                                    <td valign="top" class="name">
                                        <label><warehouse:message code="default.status.label"/></label>
                                    </td>
                                    <td valign="top" class="value">
                                        ${order.status}
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="yui-u">
                    <div class="box">
                        <h2>
                            <warehouse:message code="default.create.label" args="[entityName]"/>
                        </h2>
                        <g:hasErrors bean="${followUp}">
                            <div class="errors" role="alert" aria-label="error-message">
                                <g:renderErrors bean="${followUp}" as="list"/>
                            </div>
                        </g:hasErrors>
                        <g:form controller="purchaseOrderFollowUp" action="save" orderId="${order.id}">
                            <table>
                                <tbody>
                                    <tr class="prop">
                                        <td valign="top" class="name">
                                            <label for="followUpDate">
                                                <warehouse:message code="purchaseOrderFollowUp.followUpDate.label" default="Follow-up Date"/> <span class="required">*</span>
                                            </label>
                                        </td>
                                        <td valign="top" class="value">
                                            <input type="text" id="followUpDate" name="followUpDate" class="datepicker" required
                                                   value="${followUp.followUpDate?.format('MM/dd/yyyy') ?: new Date().format('MM/dd/yyyy')}"/>
                                        </td>
                                    </tr>
                                    <tr class="prop">
                                        <td valign="top" class="name">
                                            <label for="nextFollowUpDate">
                                                <warehouse:message code="purchaseOrderFollowUp.nextFollowUpDate.label" default="Next Follow-up Date"/>
                                            </label>
                                        </td>
                                        <td valign="top" class="value">
                                            <input type="text" id="nextFollowUpDate" name="nextFollowUpDate" class="datepicker"
                                                   value="${followUp.nextFollowUpDate?.format('MM/dd/yyyy')}"/>
                                        </td>
                                    </tr>
                                    <tr class="prop">
                                        <td valign="top" class="name">
                                            <label for="notes">
                                                <warehouse:message code="default.notes.label" default="Notes"/>
                                            </label>
                                        </td>
                                        <td valign="top" class="value">
                                            <textarea id="notes" name="notes" rows="5" cols="50">${followUp.notes}</textarea>
                                        </td>
                                    </tr>
                                    <tr class="prop">
                                        <td valign="top" class="name">
                                            <label for="status">
                                                <warehouse:message code="default.status.label"/>
                                            </label>
                                        </td>
                                        <td valign="top" class="value">
                                            <select id="status" name="status">
                                                <option value="PENDING" ${followUp.status == org.pih.warehouse.order.FollowUpStatus.PENDING ? 'selected' : ''}>
                                                    <warehouse:message code="purchaseOrderFollowUp.status.pending.label" default="Pending"/>
                                                </option>
                                                <option value="COMPLETED" ${followUp.status == org.pih.warehouse.order.FollowUpStatus.COMPLETED ? 'selected' : ''}>
                                                    <warehouse:message code="purchaseOrderFollowUp.status.completed.label" default="Completed"/>
                                                </option>
                                                <option value="DEFERRED" ${followUp.status == org.pih.warehouse.order.FollowUpStatus.DEFERRED ? 'selected' : ''}>
                                                    <warehouse:message code="purchaseOrderFollowUp.status.deferred.label" default="Deferred"/>
                                                </option>
                                                <option value="CANCELLED" ${followUp.status == org.pih.warehouse.order.FollowUpStatus.CANCELLED ? 'selected' : ''}>
                                                    <warehouse:message code="purchaseOrderFollowUp.status.cancelled.label" default="Cancelled"/>
                                                </option>
                                            </select>
                                        </td>
                                    </tr>
                                </tbody>
                            </table>
                            <div class="buttons">
                                <input type="submit" class="button" value="${warehouse.message(code: 'default.save.label')}" />
                                <g:link controller="purchaseOrderFollowUp" action="list" orderId="${order.id}" class="button">
                                    ${warehouse.message(code: 'default.cancel.label')}
                                </g:link>
                            </div>
                        </g:form>
                    </div>
                </div>
            </div>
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
