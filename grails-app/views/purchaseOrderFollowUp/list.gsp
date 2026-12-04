<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
        <meta name="layout" content="custom" />
        <g:set var="entityName" value="${warehouse.message(code: 'purchaseOrderFollowUp.label', default: 'Purchase Order Follow-ups')}" />
        <title><warehouse:message code="default.list.label" args="[entityName]" /></title>
    </head>
    <body>
        <div class="body">
            <g:if test="${flash.message}">
                <div class="message" role="status" aria-label="message">${flash.message}</div>
            </g:if>

            <div class="buttonBar">
                <g:link controller="purchaseOrderFollowUp" action="create" orderId="${order.id}" class="button">
                    <img src="${resource(dir: 'images/icons/silk', file: 'add.png')}" />&nbsp;
                    <warehouse:message code="default.create.label" args="[entityName]"/>
                </g:link>
                <g:link controller="order" action="show" id="${order.id}" class="button">
                    <warehouse:message code="default.back.label"/>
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
                                <tr class="prop">
                                    <td valign="top" class="name">
                                        <label><warehouse:message code="order.expectedDeliveryDate.label" default="Expected Delivery Date"/></label>
                                    </td>
                                    <td valign="top" class="value">
                                        <g:formatDate format="MM/dd/yyyy" date="${order.expectedDeliveryDate}"/>
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="yui-u">
                    <div class="box">
                        <h2>
                            <warehouse:message code="default.list.label" args="[entityName]"/>
                            <small>(${followUpsTotal} ${warehouse.message(code: 'default.records.label', default: 'records')})</small>
                        </h2>
                        <table>
                            <thead>
                                <tr>
                                    <th>${warehouse.message(code: 'default.actions.label')}</th>
                                    <th>${warehouse.message(code: 'default.status.label')}</th>
                                    <th>${warehouse.message(code: 'purchaseOrderFollowUp.followUpDate.label', default: 'Follow-up Date')}</th>
                                    <th>${warehouse.message(code: 'purchaseOrderFollowUp.nextFollowUpDate.label', default: 'Next Follow-up')}</th>
                                    <th>${warehouse.message(code: 'default.notes.label', default: 'Notes')}</th>
                                    <th>${warehouse.message(code: 'purchaseOrderFollowUp.followedBy.label', default: 'Followed By')}</th>
                                </tr>
                            </thead>
                            <tbody>
                                <g:unless test="${followUps}">
                                    <tr>
                                        <td colspan="6">
                                            <div class="message">${warehouse.message(code: 'default.no.records.found.message', args: [entityName])}</div>
                                        </td>
                                    </tr>
                                </g:unless>
                                <g:each var="followUp" in="${followUps}">
                                    <tr>
                                        <td class="actions">
                                            <g:if test="${followUp.status == org.pih.warehouse.order.FollowUpStatus.PENDING}">
                                                <g:link controller="purchaseOrderFollowUp" action="complete" id="${followUp.id}" class="button">
                                                    <warehouse:message code="purchaseOrderFollowUp.complete.label" default="Complete"/>
                                                </g:link>
                                                <g:link controller="purchaseOrderFollowUp" action="defer" id="${followUp.id}" class="button">
                                                    <warehouse:message code="purchaseOrderFollowUp.defer.label" default="Defer"/>
                                                </g:link>
                                            </g:if>
                                            <g:link controller="purchaseOrderFollowUp" action="edit" id="${followUp.id}" class="button">
                                                <warehouse:message code="default.edit.label"/>
                                            </g:link>
                                            <g:link controller="purchaseOrderFollowUp" action="delete" id="${followUp.id}" class="button" onclick="return confirm('${warehouse.message(code: 'default.delete.confirm.message', args: [entityName])}')">
                                                <warehouse:message code="default.delete.label"/>
                                            </g:link>
                                        </td>
                                        <td>
                                            <span class="status ${followUp.status?.toString()?.toLowerCase()}">${followUp.status}</span>
                                        </td>
                                        <td><g:formatDate format="MM/dd/yyyy" date="${followUp.followUpDate}"/></td>
                                        <td><g:formatDate format="MM/dd/yyyy" date="${followUp.nextFollowUpDate}"/></td>
                                        <td>${followUp.notes ?: '-'}</td>
                                        <td>${followUp.followedBy?.name ?: '-'}</td>
                                    </tr>
                                </g:each>
                            </tbody>
                        </table>

                        <div class="paginateButtons">
                            <g:paginate total="${followUpsTotal}" params="${params}"/>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </body>
</html>
