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

import spock.lang.Specification

class PurchaseOrderFollowUpSpec extends Specification {

    def "test default status is PENDING"() {
        given:
        def followUp = new PurchaseOrderFollowUp()

        expect:
        followUp.status == FollowUpStatus.PENDING
    }

    def "test followUpDate is required"() {
        given:
        def followUp = new PurchaseOrderFollowUp()
        followUp.validate()

        expect:
        followUp.hasErrors('followUpDate')
    }

    def "test order is required"() {
        given:
        def followUp = new PurchaseOrderFollowUp()
        followUp.followUpDate = new Date()
        followUp.validate()

        expect:
        followUp.hasErrors('order')
    }

    def "test valid follow-up can be saved"() {
        given:
        def order = new Order(orderNumber: "PO-2024-001", name: "Test PO")
        def followUp = new PurchaseOrderFollowUp(
            order: order,
            followUpDate: new Date(),
            notes: "Test follow-up",
            status: FollowUpStatus.PENDING
        )

        expect:
        followUp.validate()
        !followUp.hasErrors()
    }

    def "test nextFollowUpDate is optional"() {
        given:
        def order = new Order(orderNumber: "PO-2024-001", name: "Test PO")
        def followUp = new PurchaseOrderFollowUp(
            order: order,
            followUpDate: new Date(),
            nextFollowUpDate: null,
            notes: "Test follow-up"
        )

        expect:
        followUp.validate()
        !followUp.hasErrors()
    }

    def "test status can be changed to COMPLETED"() {
        given:
        def order = new Order(orderNumber: "PO-2024-001", name: "Test PO")
        def followUp = new PurchaseOrderFollowUp(
            order: order,
            followUpDate: new Date(),
            status: FollowUpStatus.PENDING
        )

        when:
        followUp.status = FollowUpStatus.COMPLETED

        then:
        followUp.status == FollowUpStatus.COMPLETED
    }

    def "test status can be changed to DEFERRED"() {
        given:
        def order = new Order(orderNumber: "PO-2024-001", name: "Test PO")
        def followUp = new PurchaseOrderFollowUp(
            order: order,
            followUpDate: new Date(),
            status: FollowUpStatus.PENDING
        )

        when:
        followUp.status = FollowUpStatus.DEFERRED
        followUp.nextFollowUpDate = new Date() + 7

        then:
        followUp.status == FollowUpStatus.DEFERRED
        followUp.nextFollowUpDate != null
    }

    def "test status can be changed to CANCELLED"() {
        given:
        def order = new Order(orderNumber: "PO-2024-001", name: "Test PO")
        def followUp = new PurchaseOrderFollowUp(
            order: order,
            followUpDate: new Date(),
            status: FollowUpStatus.PENDING
        )

        when:
        followUp.status = FollowUpStatus.CANCELLED

        then:
        followUp.status == FollowUpStatus.CANCELLED
    }

    def "test notes field accepts long text"() {
        given:
        def order = new Order(orderNumber: "PO-2024-001", name: "Test PO")
        def longNotes = "A" * 1000
        def followUp = new PurchaseOrderFollowUp(
            order: order,
            followUpDate: new Date(),
            notes: longNotes
        )

        expect:
        followUp.validate()
        !followUp.hasErrors()
        followUp.notes == longNotes
    }

    def "test followedBy is optional"() {
        given:
        def order = new Order(orderNumber: "PO-2024-001", name: "Test PO")
        def followUp = new PurchaseOrderFollowUp(
            order: order,
            followUpDate: new Date(),
            followedBy: null
        )

        expect:
        followUp.validate()
        !followUp.hasErrors()
    }
}
