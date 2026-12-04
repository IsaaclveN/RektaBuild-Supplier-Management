# Supplier → Inventory API Contract

**Status:** DRAFT - Pending Inventory team review and agreement  
**Date:** December 4, 2026  
**Owner:** Supplier Module  
**Consumer:** Inventory Module  

---

## Overview

This document defines the proposed API contract for Supplier to Inventory handoff of approved purchase orders and delivery details. The contract covers:

- Approved PO transmission
- Delivery tracking (partial deliveries, damaged/rejected quantities)
- Cancellations
- Acknowledgements
- Retries and duplicate handling

**Important:** This contract is a proposal for joint review. The actual Inventory receiving endpoint does not yet exist. Do not implement calls to this contract until Inventory confirms the endpoint and agrees on the contract.

---

## Authentication

**Method:** Bearer Token  
**Header:** `Authorization: Bearer <INVENTORY_TO_SUPPLY_TOKEN>`  
**Token Source:** Environment variable `INVENTORY_TO_SUPPLY_TOKEN` (same token used for product catalog endpoint)

**Error Responses:**
- `401 Unauthorized`: Missing or invalid Bearer token
- `503 Service Unavailable`: Token not configured on server

---

## Base URL

```
https://supplier.petcareplus.tech/openboxes/api/integration/inventory/purchase-orders
```

---

## Endpoints

### 1. Send Approved Purchase Order

**Purpose:** Transmit an approved PO to Inventory for receiving preparation.

**Method:** `POST`  
**Path:** `/api/integration/inventory/purchase-orders`  
**Idempotency Key:** `orderNumber` (used to prevent duplicate sends)

#### Request Body

```json
{
  "orderNumber": "PO-2024-001",
  "action": "send",
  "expectedDeliveryDate": "2024-12-15",
  "notes": "Urgent delivery required for project X",
  "items": [
    {
      "productCode": "CEM-001",
      "productName": "Portland Cement 40kg",
      "quantityOrdered": 100,
      "unitOfMeasure": "bag",
      "unitPrice": 150.00,
      "totalPrice": 15000.00
    },
    {
      "productCode": "STL-002",
      "productName": "Steel Bar 10mm",
      "quantityOrdered": 50,
      "unitOfMeasure": "piece",
      "unitPrice": 250.00,
      "totalPrice": 12500.00
    }
  ]
}
```

**Fields:**
- `orderNumber` (required): Unique PO number from Supplier system
- `action` (required): Must be `"send"` for initial transmission
- `expectedDeliveryDate` (optional): ISO 8601 date when Supplier expects delivery
- `notes` (optional): Additional delivery instructions
- `items` (required): Array of PO line items
  - `productCode` (required): Stable product identifier (SKU)
  - `productName` (required): Human-readable product name
  - `quantityOrdered` (required): Quantity ordered from supplier
  - `unitOfMeasure` (required): Unit of measure code
  - `unitPrice` (required): Unit price in PO currency
  - `totalPrice` (required): Line total (quantity × unitPrice)

#### Response (Success - 200)

```json
{
  "data": {
    "orderId": "uuid-of-order",
    "orderNumber": "PO-2024-001",
    "status": "SENT_TO_INVENTORY",
    "supplierId": "uuid-of-supplier-org",
    "supplierName": "ABC Construction Supply",
    "dateApproved": "2024-12-04T10:30:00Z",
    "expectedDeliveryDate": "2024-12-15",
    "currencyCode": "PHP",
    "totalAmount": 27500.00,
    "approvedBy": "Manager Name",
    "sentAt": "2024-12-04T14:30:00Z",
    "items": [
      {
        "productCode": "CEM-001",
        "productName": "Portland Cement 40kg",
        "quantityOrdered": 100,
        "unitOfMeasure": "bag",
        "unitPrice": 150.00,
        "totalPrice": 15000.00
      },
      {
        "productCode": "STL-002",
        "productName": "Steel Bar 10mm",
        "quantityOrdered": 50,
        "unitOfMeasure": "piece",
        "unitPrice": 250.00,
        "totalPrice": 12500.00
      }
    ]
  }
}
```

**Status Values:**
- `SENT_TO_INVENTORY`: PO successfully transmitted to Inventory
- `ACKNOWLEDGED`: Inventory has confirmed receipt of PO (future state)
- `FAILED`: Transmission failed (future state)

#### Error Responses

**400 Bad Request - Invalid Request**
```json
{
  "errorCode": 400,
  "errorMessage": "Invalid request: orderNumber is required"
}
```

**401 Unauthorized - Invalid Token**
```json
{
  "errorCode": 401,
  "errorMessage": "Unauthorized"
}
```

**403 Forbidden - Order Not Approved**
```json
{
  "errorCode": 403,
  "errorMessage": "Order PO-2024-001 is not approved. Current status: PENDING"
}
```

**404 Not Found - Order Not Found**
```json
{
  "errorCode": 404,
  "errorMessage": "Order PO-2024-001 not found"
}
```

**409 Conflict - Duplicate Request**
```json
{
  "errorCode": 409,
  "errorMessage": "Order PO-2024-001 has already been sent to Inventory"
}
```

**503 Service Unavailable - Token Not Configured**
```json
{
  "errorCode": 503,
  "errorMessage": "Service authentication is not configured"
}
```

---

### 2. Update Delivery Status

**Purpose:** Update delivery information for a sent PO (partial deliveries, damaged/rejected quantities).

**Method:** `POST`  
**Path:** `/api/integration/inventory/purchase-orders/delivery-update`  
**Idempotency Key:** `deliveryId` + `orderNumber`

#### Request Body

```json
{
  "orderNumber": "PO-2024-001",
  "deliveryId": "DEL-2024-001-001",
  "action": "update_delivery",
  "deliveryDate": "2024-12-15",
  "items": [
    {
      "productCode": "CEM-001",
      "quantityDelivered": 100,
      "quantityAccepted": 95,
      "quantityDamaged": 3,
      "quantityRejected": 2
    },
    {
      "productCode": "STL-002",
      "quantityDelivered": 50,
      "quantityAccepted": 50,
      "quantityDamaged": 0,
      "quantityRejected": 0
    }
  ]
}
```

**Fields:**
- `orderNumber` (required): PO number
- `deliveryId` (required): Unique delivery identifier (for partial deliveries)
- `action` (required): Must be `"update_delivery"`
- `deliveryDate` (required): ISO 8601 date of delivery
- `items` (required): Array of delivery line items
  - `productCode` (required): Product identifier
  - `quantityDelivered` (required): Total quantity delivered
  - `quantityAccepted` (required): Quantity accepted into stock
  - `quantityDamaged` (required): Quantity damaged (not accepted)
  - `quantityRejected` (required): Quantity rejected (not accepted)

**Note:** `quantityDelivered` should equal `quantityAccepted + quantityDamaged + quantityRejected`

#### Response (Success - 200)

```json
{
  "data": {
    "orderNumber": "PO-2024-001",
    "deliveryId": "DEL-2024-001-001",
    "status": "DELIVERY_RECORDED",
    "deliveryDate": "2024-12-15",
    "items": [
      {
        "productCode": "CEM-001",
        "quantityDelivered": 100,
        "quantityAccepted": 95,
        "quantityDamaged": 3,
        "quantityRejected": 2
      },
      {
        "productCode": "STL-002",
        "quantityDelivered": 50,
        "quantityAccepted": 50,
        "quantityDamaged": 0,
        "quantityRejected": 0
      }
    ]
  }
}
```

#### Error Responses

**400 Bad Request - Invalid Quantities**
```json
{
  "errorCode": 400,
  "errorMessage": "Invalid quantities: quantityDelivered (100) must equal quantityAccepted (95) + quantityDamaged (3) + quantityRejected (2)"
}
```

**404 Not Found - Order Not Found**
```json
{
  "errorCode": 404,
  "errorMessage": "Order PO-2024-001 not found or not sent to Inventory"
}
```

**409 Conflict - Duplicate Delivery**
```json
{
  "errorCode": 409,
  "errorMessage": "Delivery DEL-2024-001-001 has already been recorded for order PO-2024-001"
}
```

---

### 3. Cancel Purchase Order

**Purpose:** Cancel a sent PO before delivery.

**Method:** `POST`  
**Path:** `/api/integration/inventory/purchase-orders/cancel`  
**Idempotency Key:** `orderNumber`

#### Request Body

```json
{
  "orderNumber": "PO-2024-001",
  "action": "cancel",
  "reason": "Supplier unable to fulfill order",
  "cancelledBy": "Procurement Manager"
}
```

**Fields:**
- `orderNumber` (required): PO number
- `action` (required): Must be `"cancel"`
- `reason` (required): Cancellation reason
- `cancelledBy` (required): Person who cancelled

#### Response (Success - 200)

```json
{
  "data": {
    "orderNumber": "PO-2024-001",
    "status": "CANCELLED",
    "cancelledAt": "2024-12-10T09:15:00Z",
    "reason": "Supplier unable to fulfill order",
    "cancelledBy": "Procurement Manager"
  }
}
```

#### Error Responses

**400 Bad Request - Invalid State**
```json
{
  "errorCode": 400,
  "errorMessage": "Cannot cancel order PO-2024-001: delivery already recorded"
}
```

**404 Not Found - Order Not Found**
```json
{
  "errorCode": 404,
  "errorMessage": "Order PO-2024-001 not found or not sent to Inventory"
}
```

---

### 4. Acknowledge Receipt

**Purpose:** Inventory acknowledges receipt of PO transmission.

**Method:** `POST`  
**Path:** `/api/integration/inventory/purchase-orders/acknowledge`  
**Idempotency Key:** `orderNumber`

#### Request Body

```json
{
  "orderNumber": "PO-2024-001",
  "action": "acknowledge",
  "acknowledgedBy": "Inventory Manager",
  "notes": "PO received and queued for receiving"
}
```

**Fields:**
- `orderNumber` (required): PO number
- `action` (required): Must be `"acknowledge"`
- `acknowledgedBy` (required): Person who acknowledged
- `notes` (optional): Acknowledgement notes

#### Response (Success - 200)

```json
{
  "data": {
    "orderNumber": "PO-2024-001",
    "status": "ACKNOWLEDGED",
    "acknowledgedAt": "2024-12-04T15:00:00Z",
    "acknowledgedBy": "Inventory Manager",
    "notes": "PO received and queued for receiving"
  }
}
```

#### Error Responses

**400 Bad Request - Invalid State**
```json
{
  "errorCode": 400,
  "errorMessage": "Cannot acknowledge order PO-2024-001: order not in SENT_TO_INVENTORY status"
}
```

**404 Not Found - Order Not Found**
```json
{
  "errorCode": 404,
  "errorMessage": "Order PO-2024-001 not found"
}
```

---

## Retry and Duplicate Handling

### Idempotency

All endpoints use idempotency keys to prevent duplicate processing:

- **Send PO:** `orderNumber` - if PO already sent, return 409 Conflict
- **Update Delivery:** `deliveryId` + `orderNumber` - if delivery already recorded, return 409 Conflict
- **Cancel PO:** `orderNumber` - if already cancelled, return 409 Conflict
- **Acknowledge:** `orderNumber` - if already acknowledged, return 409 Conflict

### Retry Strategy

**For Supplier (sending to Inventory):**
- Retry on network errors (5xx, timeout) with exponential backoff
- Do NOT retry on 4xx errors (client errors)
- Maximum 3 retries
- Log all retry attempts

**For Inventory (receiving from Supplier):**
- Acknowledge receipt immediately upon successful validation
- Process asynchronously if needed
- Return 200 OK even if processing is queued

### Duplicate Detection

**Supplier Side:**
- Track `orderNumber` in `POHandoffTracking` table
- Check if PO already has status `SENT_TO_INVENTORY` before sending
- Return 409 Conflict if duplicate detected

**Inventory Side:**
- Check if `orderNumber` already exists in receiving queue
- Return 409 Conflict if duplicate detected
- Do not double-count stock

---

## Data Mapping

### Supplier → Inventory Field Mapping

| Supplier Field | Inventory Field | Notes |
|----------------|-----------------|-------|
| `orderNumber` | `poNumber` | Unique identifier |
| `supplierId` | `supplierCode` | Stable supplier ID |
| `supplierName` | `supplierName` | Display name |
| `dateApproved` | `approvalDate` | When PO was approved |
| `expectedDeliveryDate` | `expectedDeliveryDate` | When delivery expected |
| `currencyCode` | `currency` | Currency code |
| `totalAmount` | `totalAmount` | PO total |
| `items[].productCode` | `items[].sku` | Product identifier |
| `items[].quantityOrdered` | `items[].quantityOrdered` | Ordered quantity |
| `items[].unitOfMeasure` | `items[].uom` | Unit of measure |

### Delivery Update Field Mapping

| Supplier Field | Inventory Field | Notes |
|----------------|-----------------|-------|
| `deliveryId` | `deliveryNumber` | Unique delivery ID |
| `deliveryDate` | `deliveryDate` | Actual delivery date |
| `items[].quantityDelivered` | `items[].quantityReceived` | Total received |
| `items[].quantityAccepted` | `items[].quantityAccepted` | Accepted into stock |
| `items[].quantityDamaged` | `items[].quantityDamaged` | Damaged (not accepted) |
| `items[].quantityRejected` | `items[].quantityRejected` | Rejected (not accepted) |

---

## Status Transitions

### PO Handoff Status (Supplier Side)

```
PENDING → SENT_TO_INVENTORY → ACKNOWLEDGED → COMPLETED
                ↓
              FAILED (with error details)
                ↓
              CANCELLED
```

**States:**
- `PENDING`: PO approved but not yet sent to Inventory
- `SENT_TO_INVENTORY`: PO transmitted, awaiting Inventory acknowledgement
- `ACKNOWLEDGED`: Inventory confirmed receipt
- `COMPLETED`: All deliveries received and accepted
- `FAILED`: Transmission failed (with error details)
- `CANCELLED`: PO cancelled before delivery

### Delivery Status (Inventory Side)

```
PENDING → PARTIALLY_DELIVERED → FULLY_DELIVERED → COMPLETED
                ↓
              CANCELLED
```

---

## Implementation Notes

### Supplier Side (This Module)

**New Domain:** `POHandoffTracking`
- Tracks handoff status for each PO
- Stores timestamps and error details
- Links to Order domain

**New Controller:** `SupplierIntegrationApiController`
- Exposes endpoints for Inventory to call
- Validates Bearer token
- Checks PO status before allowing send

**Modified Domain:** `Order`
- Add `expectedDeliveryDate` field
- Add relationship to `POHandoffTracking`

### Inventory Side (To Be Implemented)

**Required Endpoints:**
- `POST /api/receiving/purchase-orders` - Receive PO from Supplier
- `POST /api/receiving/deliveries` - Record delivery details
- `POST /api/receiving/cancellations` - Process PO cancellation
- `POST /api/receiving/acknowledgements` - Send acknowledgement to Supplier

**Required Fields:**
- Receiving queue for incoming POs
- Delivery tracking with partial delivery support
- Damaged/rejected quantity tracking
- Stock update logic (only accepted quantity increases stock)

---

## Testing Checklist

### Supplier Side Tests
- [ ] Send approved PO successfully
- [ ] Reject send for non-approved PO
- [ ] Reject duplicate send (same orderNumber)
- [ ] Validate Bearer token authentication
- [ ] Record handoff status and timestamps
- [ ] Handle transmission failures with retry

### Inventory Side Tests (To Be Defined)
- [ ] Receive PO and create receiving queue entry
- [ ] Record partial delivery
- [ ] Record damaged/rejected quantities
- [ ] Update stock only for accepted quantities
- [ ] Send acknowledgement to Supplier
- [ ] Handle duplicate PO transmission
- [ ] Handle PO cancellation

### End-to-End Test
- [ ] Supplier sends PO → Inventory receives → Inventory acknowledges → Supplier updates status
- [ ] Supplier sends PO → Inventory records partial delivery → Supplier updates delivery status
- [ ] Supplier sends PO → Inventory records damaged/rejected → Stock updated correctly
- [ ] Supplier cancels PO → Inventory processes cancellation

---

## Open Questions for Inventory Team

1. **Endpoint URL:** What is the exact URL for Inventory's receiving endpoint?
2. **Authentication:** Will Inventory use the same Bearer token, or a different token?
3. **Partial Deliveries:** How will Inventory handle multiple deliveries for one PO?
4. **Damaged/Rejected:** Will Inventory track damaged/rejected separately or combine them?
5. **Cancellations:** Can Inventory cancel a PO after partial delivery?
6. **Retries:** What is Inventory's retry policy for failed transmissions?
7. **Acknowledgement:** Will Inventory send acknowledgement synchronously or asynchronously?
8. **Error Handling:** How will Inventory handle invalid product codes or quantities?

---

## Approval

**Supplier Module Owner:** ___________________  
**Inventory Module Owner:** ___________________  
**Date:** ___________________  

---

**Document Version:** 1.0  
**Last Updated:** December 4, 2026
