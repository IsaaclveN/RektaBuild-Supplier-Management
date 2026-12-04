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

import grails.validation.ValidationException
import org.pih.warehouse.core.ActivityCode
import org.pih.warehouse.core.Location
import org.pih.warehouse.core.Person
import org.pih.warehouse.core.User

class PurchaseOrderFollowUpController {

    static allowedMethods = [save: "POST", update: "POST", delete: ["GET", "POST"]]

    def index() {
        redirect(action: "list", params: params)
    }

    def list() {
        params.max = Math.min(params.max ? params.int('max') : 20, 100)
        params.offset = params.offset ? params.int("offset") : 0

        def order = Order.get(params.orderId)
        if (!order) {
            flash.message = "Order not found"
            redirect(controller: "order", action: "list")
            return
        }

        def followUps = PurchaseOrderFollowUp.findAllByOrder(order, [sort: "followUpDate", order: "desc", max: params.max, offset: params.offset])

        [order: order, followUps: followUps, followUpsTotal: followUps.totalCount]
    }

    def create() {
        def order = Order.get(params.orderId)
        if (!order) {
            flash.message = "Order not found"
            redirect(controller: "order", action: "list")
            return
        }

        Location currentLocation = Location.get(session.warehouse.id)
        if (!currentLocation.supports(ActivityCode.PLACE_ORDER)) {
            throw new UnsupportedOperationException("${warehouse.message(code: 'errors.noPermissions.label')}")
        }

        [order: order, followUp: new PurchaseOrderFollowUp(order: order)]
    }

    def save() {
        def order = Order.get(params.orderId)
        if (!order) {
            flash.message = "Order not found"
            redirect(controller: "order", action: "list")
            return
        }

        Location currentLocation = Location.get(session.warehouse.id)
        if (!currentLocation.supports(ActivityCode.PLACE_ORDER)) {
            throw new UnsupportedOperationException("${warehouse.message(code: 'errors.noPermissions.label')}")
        }

        PurchaseOrderFollowUp followUp = new PurchaseOrderFollowUp(params)
        followUp.order = order

        // Parse dates
        if (params.followUpDate) {
            followUp.followUpDate = Date.parse("MM/dd/yyyy", params.followUpDate)
        }
        if (params.nextFollowUpDate) {
            followUp.nextFollowUpDate = Date.parse("MM/dd/yyyy", params.nextFollowUpDate)
        }

        // Set followed by current user
        User currentUser = User.get(session.user.id)
        if (currentUser) {
            followUp.followedBy = currentUser.person
        }

        if (followUp.save(flush: true)) {
            flash.message = "Follow-up saved successfully"
            redirect(controller: "purchaseOrderFollowUp", action: "list", orderId: order.id)
        } else {
            render(view: "create", model: [order: order, followUp: followUp])
        }
    }

    def edit() {
        def followUp = PurchaseOrderFollowUp.get(params.id)
        if (!followUp) {
            flash.message = "Follow-up not found"
            redirect(controller: "order", action: "list")
            return
        }

        Location currentLocation = Location.get(session.warehouse.id)
        if (!currentLocation.supports(ActivityCode.PLACE_ORDER)) {
            throw new UnsupportedOperationException("${warehouse.message(code: 'errors.noPermissions.label')}")
        }

        [followUp: followUp, order: followUp.order]
    }

    def update() {
        def followUp = PurchaseOrderFollowUp.get(params.id)
        if (!followUp) {
            flash.message = "Follow-up not found"
            redirect(controller: "order", action: "list")
            return
        }

        Location currentLocation = Location.get(session.warehouse.id)
        if (!currentLocation.supports(ActivityCode.PLACE_ORDER)) {
            throw new UnsupportedOperationException("${warehouse.message(code: 'errors.noPermissions.label')}")
        }

        followUp.properties = params

        // Parse dates
        if (params.followUpDate) {
            followUp.followUpDate = Date.parse("MM/dd/yyyy", params.followUpDate)
        }
        if (params.nextFollowUpDate) {
            followUp.nextFollowUpDate = Date.parse("MM/dd/yyyy", params.nextFollowUpDate)
        }

        // Set followed by current user
        User currentUser = User.get(session.user.id)
        if (currentUser) {
            followUp.followedBy = currentUser.person
        }

        if (followUp.save(flush: true)) {
            flash.message = "Follow-up updated successfully"
            redirect(controller: "purchaseOrderFollowUp", action: "list", orderId: followUp.order.id)
        } else {
            render(view: "edit", model: [followUp: followUp, order: followUp.order])
        }
    }

    def delete() {
        def followUp = PurchaseOrderFollowUp.get(params.id)
        if (!followUp) {
            flash.message = "Follow-up not found"
            redirect(controller: "order", action: "list")
            return
        }

        Location currentLocation = Location.get(session.warehouse.id)
        if (!currentLocation.supports(ActivityCode.PLACE_ORDER)) {
            throw new UnsupportedOperationException("${warehouse.message(code: 'errors.noPermissions.label')}")
        }

        def orderId = followUp.order.id
        followUp.delete(flush: true)
        flash.message = "Follow-up deleted successfully"
        redirect(controller: "purchaseOrderFollowUp", action: "list", orderId: orderId)
    }

    def complete() {
        def followUp = PurchaseOrderFollowUp.get(params.id)
        if (!followUp) {
            flash.message = "Follow-up not found"
            redirect(controller: "order", action: "list")
            return
        }

        Location currentLocation = Location.get(session.warehouse.id)
        if (!currentLocation.supports(ActivityCode.PLACE_ORDER)) {
            throw new UnsupportedOperationException("${warehouse.message(code: 'errors.noPermissions.label')}")
        }

        followUp.status = FollowUpStatus.COMPLETED
        followUp.followUpDate = new Date()

        User currentUser = User.get(session.user.id)
        if (currentUser) {
            followUp.followedBy = currentUser.person
        }

        if (followUp.save(flush: true)) {
            flash.message = "Follow-up marked as completed"
        } else {
            flash.message = "Error marking follow-up as completed"
        }

        redirect(controller: "purchaseOrderFollowUp", action: "list", orderId: followUp.order.id)
    }

    def defer() {
        def followUp = PurchaseOrderFollowUp.get(params.id)
        if (!followUp) {
            flash.message = "Follow-up not found"
            redirect(controller: "order", action: "list")
            return
        }

        Location currentLocation = Location.get(session.warehouse.id)
        if (!currentLocation.supports(ActivityCode.PLACE_ORDER)) {
            throw new UnsupportedOperationException("${warehouse.message(code: 'errors.noPermissions.label')}")
        }

        followUp.status = FollowUpStatus.DEFERRED

        if (params.nextFollowUpDate) {
            followUp.nextFollowUpDate = Date.parse("MM/dd/yyyy", params.nextFollowUpDate)
        }

        User currentUser = User.get(session.user.id)
        if (currentUser) {
            followUp.followedBy = currentUser.person
        }

        if (followUp.save(flush: true)) {
            flash.message = "Follow-up deferred"
        } else {
            flash.message = "Error deferring follow-up"
        }

        redirect(controller: "purchaseOrderFollowUp", action: "list", orderId: followUp.order.id)
    }
}
