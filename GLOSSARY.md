# Glossary

The words this project uses for its own domain: stock and counter sales for small local retail shops. Use them in code, issues, tests and chat; avoid the listed alternatives. General programming terms do not belong here.

## Who

**Shop**:
One retail business using the app. All its data belongs to it, and no other Shop can see it.
_Avoid_: Store, tenant, outlet, branch

**Owner**:
The person who signs in and runs a Shop. One Owner per Shop for now.
_Avoid_: User, admin, account, shopkeeper

## What is sold

**Product**:
Something the Shop sells, with a name, a selling price and a Unit.
_Avoid_: Item, SKU, article

**Unit**:
How a Product is counted: piece, kg or litre. Quantities in kg and litres can be fractional.
_Avoid_: UOM, measure

## Stock

**Stock movement**:
One recorded change to a Product's quantity, with a type, a quantity, a time and who made it. It is never edited or deleted.
_Avoid_: Transaction, entry, log

**Opening stock**:
The Stock movement that sets a Product's first quantity when it is added.
_Avoid_: Initial stock

**Stock receipt**:
A Stock movement for goods arriving at the Shop, with an optional supplier name and cost price.
_Avoid_: Purchase, GRN, inward

**Adjustment**:
A Stock movement that corrects a quantity (breakage, expiry, miscount), with a required reason.
_Avoid_: Correction, edit

**Stock on hand**:
A Product's current quantity: the sum of its Stock movements. It may go below zero when more is sold than was recorded.
_Avoid_: Inventory, balance, qty

**Reorder level**:
An optional quantity on a Product at or below which it is Low stock.
_Avoid_: Threshold, minimum, min stock

**Low stock**:
The state of a Product whose Stock on hand is at or below its Reorder level.
_Avoid_: Alert, shortage

## Selling

**Sale**:
One completed counter sale: its Sale lines and a total. Saving it takes the sold quantities out of stock. A Sale is never edited; a mistake is fixed with an Adjustment.
_Avoid_: Order, bill, invoice, transaction

**Sale line**:
One Product in a Sale, with its quantity and the price at the time of sale.
_Avoid_: Item, row
