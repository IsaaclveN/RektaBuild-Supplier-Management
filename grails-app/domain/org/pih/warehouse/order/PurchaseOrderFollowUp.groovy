/**
 * Copyright (c) 2026 Rekta Build Materials Supply Inc.  All rights reserved.
 * The use and distribution terms for this software are covered by the
 * Eclipse Public License 1.0 (http://opensource.org/licenses/eclipse-1.0.php)
 * which can be found in the file epl-v10.html at the root of this distribution.
 * By using this software in any fashion, you are agreeing to be bound by
 * the terms of this license.
 * You must not remove this notice, or any other, from this software.
 **/
package org.pih.warehouse.order

import org.pih.warehouse.auth.AuthService
import org.pih.warehouse.core.Person

enum FollowUpStatus {
    PENDING,
    COMPLETED,
    DEFERRED,
    CANCELLED
}

class PurchaseOrderFollowUp implements Serializable {

    def beforeInsert() {
        createdBy = AuthService.currentUser
        updatedBy = AuthService.currentUser
    }

    def beforeUpdate() {
        updatedBy = AuthService.currentUser
    }

    String id
    Order order
    Date followUpDate
    Date nextFollowUpDate
    String notes
    FollowUpStatus status = FollowUpStatus.PENDING
    Person followedBy

    Person createdBy
    Person updatedBy
    Date dateCreated
    Date lastUpdated

    static belongsTo = [order: Order]

    static mapping = {
        id generator: 'uuid'
    }

    static constraints = {
        order(nullable: false)
        followUpDate(nullable: false)
        nextFollowUpDate(nullable: true)
        notes(nullable: true)
        status(nullable: false)
        followedBy(nullable: true)
        createdBy(nullable: true)
        updatedBy(nullable: true)
        dateCreated(nullable: true)
        lastUpdated(nullable: true)
    }
}
