# Lokko - Digital Lock Management System

A comprehensive Clarity smart contract for the Stacks blockchain that provides secure digital lock management with granular access control, ownership transfer, and complete audit trail capabilities.

## Overview

Lokko (meaning "lock" in several languages) is a blockchain-based digital locking system that enables users to create, manage, and control access to virtual locks. Perfect for IoT devices, access management systems, resource control, and any application requiring secure lock/unlock mechanisms with blockchain verification.

### Why Lokko?

- **Immutable Audit Trail**: Every action is recorded on the blockchain
- **Granular Permissions**: Control who can lock and unlock independently
- **Ownership Transfer**: Seamlessly transfer lock ownership
- **Decentralized**: No central authority controlling your locks
- **Transparent**: All lock states and permissions are publicly verifiable

## Features

### Core Functionality

✅ **Lock Creation & Management**
- Create unlimited digital locks with custom names
- Track lock status (engaged/disengaged)
- Update lock metadata
- Delete or transfer locks

✅ **Access Control System**
- Grant locking permissions to specific users
- Grant unlocking permissions independently
- Revoke permissions at any time
- Owner-only administrative controls

✅ **Complete History Tracking**
- Automatic recording of all lock actions
- Timestamped entries with actor information
- Sequential history for easy auditing
- Query historical events

✅ **Ownership Management**
- Transfer lock ownership to another address
- Maintain ownership chain on blockchain
- Owner verification for sensitive operations

## Contract Architecture

### Data Structures

#### Locks Map
```clarity
{ lock-id: uint }
{
    owner: principal,
    name: (string-ascii 50),
    is-locked: bool,
    created-at: uint,
    last-modified: uint
}
```

#### Access Permissions Map
```clarity
{ lock-id: uint, user: principal }
{
    can-lock: bool,
    can-unlock: bool,
    granted-at: uint,
    granted-by: principal
}
```

#### Lock History Map
```clarity
{ lock-id: uint, sequence: uint }
{
    action: (string-ascii 20),
    actor: principal,
    timestamp: uint
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity and Stacks blockchain
- Node.js (optional, for testing scripts)

### Setup

1. **Clone or create a new Clarinet project:**
```bash
clarinet new lokko-project
cd lokko-project
```

2. **Add the Lokko contract:**
```bash
# Copy the lokko.clar file to contracts directory
cp lokko.clar contracts/
```

3. **Update Clarinet.toml:**
```toml
[contracts.lokko]
path = "contracts/lokko.clar"
```

4. **Check the contract:**
```bash
clarinet check
```

5. **Run tests:**
```bash
clarinet test
```

## Usage

### Deploying the Contract

#### Using Clarinet Console
```bash
clarinet console
```

#### Deploy to Testnet
```bash
clarinet deploy --testnet
```

#### Deploy to Mainnet
```bash
clarinet deploy --mainnet
```

### Basic Operations

#### 1. Create a Lock
```clarity
(contract-call? .lokko create-lock "Front Door")
;; Returns: (ok u1) - Lock ID 1 created
```

#### 2. Engage (Lock) the Lock
```clarity
(contract-call? .lokko engage-lock u1)
;; Returns: (ok true)
```

#### 3. Disengage (Unlock) the Lock
```clarity
(contract-call? .lokko disengage-lock u1)
;; Returns: (ok true)
```

#### 4. Grant Access to Another User
```clarity
(contract-call? .lokko grant-access u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM true true)
;; Grants both lock and unlock permissions
```

#### 5. Check Lock Status
```clarity
(contract-call? .lokko get-lock-status u1)
;; Returns: (ok true) or (ok false)
```

## Function Reference

### Public Functions

#### `create-lock`
Creates a new digital lock.

**Parameters:**
- `name` (string-ascii 50): Name for the lock

**Returns:** `(response uint uint)`
- Success: Lock ID
- Error: Error code

**Example:**
```clarity
(contract-call? .lokko create-lock "Bedroom Lock")
```

---

#### `engage-lock`
Locks (engages) a digital lock.

**Parameters:**
- `lock-id` (uint): ID of the lock to engage

**Returns:** `(response bool uint)`
- Success: true
- Error: Error code

**Requirements:**
- Lock must exist
- Lock must be disengaged
- Caller must have lock permission

**Example:**
```clarity
(contract-call? .lokko engage-lock u1)
```

---

#### `disengage-lock`
Unlocks (disengages) a digital lock.

**Parameters:**
- `lock-id` (uint): ID of the lock to disengage

**Returns:** `(response bool uint)`
- Success: true
- Error: Error code

**Requirements:**
- Lock must exist
- Lock must be engaged
- Caller must have unlock permission

**Example:**
```clarity
(contract-call? .lokko disengage-lock u1)
```

---

#### `grant-access`
Grants access permissions to a user.

**Parameters:**
- `lock-id` (uint): ID of the lock
- `user` (principal): Address of the user
- `can-lock` (bool): Whether user can lock
- `can-unlock` (bool): Whether user can unlock

**Returns:** `(response bool uint)`
- Success: true
- Error: Error code

**Requirements:**
- Caller must be lock owner

**Example:**
```clarity
(contract-call? .lokko grant-access u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM true false)
;; Grants lock permission only
```

---

#### `revoke-access`
Revokes all access permissions from a user.

**Parameters:**
- `lock-id` (uint): ID of the lock
- `user` (principal): Address of the user

**Returns:** `(response bool uint)`
- Success: true
- Error: Error code

**Requirements:**
- Caller must be lock owner
- User must have existing permissions

**Example:**
```clarity
(contract-call? .lokko revoke-access u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

---

#### `transfer-ownership`
Transfers lock ownership to another address.

**Parameters:**
- `lock-id` (uint): ID of the lock
- `new-owner` (principal): Address of the new owner

**Returns:** `(response bool uint)`
- Success: true
- Error: Error code

**Requirements:**
- Caller must be current lock owner

**Example:**
```clarity
(contract-call? .lokko transfer-ownership u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

---

#### `update-lock-name`
Updates the name of a lock.

**Parameters:**
- `lock-id` (uint): ID of the lock
- `new-name` (string-ascii 50): New name for the lock

**Returns:** `(response bool uint)`
- Success: true
- Error: Error code

**Requirements:**
- Caller must be lock owner

**Example:**
```clarity
(contract-call? .lokko update-lock-name u1 "Master Bedroom")
```

---

### Read-Only Functions

#### `get-lock`
Retrieves complete lock information.

**Parameters:**
- `lock-id` (uint): ID of the lock

**Returns:** `(response (optional {...}) uint)`

**Example:**
```clarity
(contract-call? .lokko get-lock u1)
```

---

#### `get-lock-status`
Gets the current lock status.

**Parameters:**
- `lock-id` (uint): ID of the lock

**Returns:** `(response bool uint)`
- true: Locked/Engaged
- false: Unlocked/Disengaged

**Example:**
```clarity
(contract-call? .lokko get-lock-status u1)
```

---

#### `get-access-permission`
Retrieves user's access permissions for a lock.

**Parameters:**
- `lock-id` (uint): ID of the lock
- `user` (principal): Address of the user

**Returns:** `(response (optional {...}) uint)`

**Example:**
```clarity
(contract-call? .lokko get-access-permission u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

---

#### `get-lock-counter`
Gets the total number of locks created.

**Returns:** `(response uint uint)`

**Example:**
```clarity
(contract-call? .lokko get-lock-counter)
```

---

#### `is-lock-owner`
Checks if a user is the owner of a lock.

**Parameters:**
- `lock-id` (uint): ID of the lock
- `user` (principal): Address to check

**Returns:** `(response bool uint)`

**Example:**
```clarity
(contract-call? .lokko is-lock-owner u1 tx-sender)
```

---

#### `can-user-lock`
Checks if a user has permission to lock.

**Parameters:**
- `lock-id` (uint): ID of the lock
- `user` (principal): Address to check

**Returns:** `(response bool uint)`

**Example:**
```clarity
(contract-call? .lokko can-user-lock u1 tx-sender)
```

---

#### `can-user-unlock`
Checks if a user has permission to unlock.

**Parameters:**
- `lock-id` (uint): ID of the lock
- `user` (principal): Address to check

**Returns:** `(response bool uint)`

**Example:**
```clarity
(contract-call? .lokko can-user-unlock u1 tx-sender)
```

---

#### `get-lock-history-entry`
Retrieves a specific history entry.

**Parameters:**
- `lock-id` (uint): ID of the lock
- `sequence` (uint): Sequence number of the entry

**Returns:** `(response (optional {...}) uint)`

**Example:**
```clarity
(contract-call? .lokko get-lock-history-entry u1 u0)
```

---

#### `get-lock-history-count`
Gets the total number of history entries for a lock.

**Parameters:**
- `lock-id` (uint): ID of the lock

**Returns:** `(response uint uint)`

**Example:**
```clarity
(contract-call? .lokko get-lock-history-count u1)
```

---

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Operation requires lock ownership |
| u101 | `err-not-found` | Lock or permission not found |
| u102 | `err-unauthorized` | User lacks required permission |
| u103 | `err-already-exists` | Resource already exists |
| u104 | `err-lock-engaged` | Lock is already engaged |
| u105 | `err-lock-disengaged` | Lock is already disengaged |
| u106 | `err-invalid-time` | Invalid timestamp provided |
| u999 | Generic error | History recording failed |

## Examples

### Example 1: Creating a Multi-User Access System

```clarity
;; Owner creates a lock for office entrance
(contract-call? .lokko create-lock "Office Main Door")
;; Returns: (ok u1)

;; Grant employee full access
(contract-call? .lokko grant-access u1 'ST1EMPLOYEE1... true true)

;; Grant visitor unlock-only access
(contract-call? .lokko grant-access u1 'ST1VISITOR1... false true)

;; Grant security lock-only access
(contract-call? .lokko grant-access u1 'ST1SECURITY1... true false)
```

### Example 2: Temporary Access Control

```clarity
;; Create a lock
(contract-call? .lokko create-lock "Conference Room")

;; Grant access for meeting
(contract-call? .lokko grant-access u2 'ST1ATTENDEE... true true)

;; After meeting, revoke access
(contract-call? .lokko revoke-access u2 'ST1ATTENDEE...)
```

### Example 3: Lock State Management

```clarity
;; Check if locked before engaging
(let ((status (unwrap! (contract-call? .lokko get-lock-status u1) false)))
  (if status
    (print "Already locked")
    (contract-call? .lokko engage-lock u1)
  )
)
```

### Example 4: Audit Trail Retrieval

```clarity
;; Get total history entries
(contract-call? .lokko get-lock-history-count u1)
;; Returns: (ok u5)

;; Retrieve each entry
(contract-call? .lokko get-lock-history-entry u1 u0) ;; First entry
(contract-call? .lokko get-lock-history-entry u1 u1) ;; Second entry
;; ... and so on
```

### Example 5: Ownership Transfer Workflow

```clarity
;; Original owner transfers lock to new owner
(contract-call? .lokko transfer-ownership u1 'ST1NEWOWNER...)

;; Verify new ownership
(contract-call? .lokko is-lock-owner u1 'ST1NEWOWNER...)
;; Returns: (ok true)

;; New owner can now grant permissions
(as-contract 'ST1NEWOWNER...
  (contract-call? .lokko grant-access u1 'ST1EMPLOYEE... true true)
)
```

## Security Considerations

### Permission Model

1. **Owner Privileges**: Lock owners have complete control:
   - Grant/revoke access
   - Transfer ownership
   - Update lock metadata
   - Can always lock/unlock regardless of permissions

2. **User Permissions**: Non-owners require explicit permissions:
   - `can-lock`: Permission to engage the lock
   - `can-unlock`: Permission to disengage the lock
   - Permissions are independent and granular

3. **Permission Checks**: All lock/unlock operations verify:
   - Lock exists
   - Current lock state (can't lock an engaged lock)
   - User has required permission

### Best Practices

✅ **Always verify permissions before operations**
```clarity
(unwrap! (contract-call? .lokko can-user-lock u1 tx-sender) err-unauthorized)
```

✅ **Check lock status before state changes**
```clarity
(let ((status (unwrap! (contract-call? .lokko get-lock-status u1) err-not-found)))
  ;; Proceed based on status
)
```

✅ **Use history for auditing**
- Review history entries periodically
- Monitor for unauthorized access attempts
- Track usage patterns

✅ **Implement frontend validation**
- Check permissions before allowing UI actions
- Display lock status in real-time
- Show user's current permissions

⚠️ **Security Warnings**

- **Ownership Transfer**: Cannot be undone without new owner cooperation
- **Permission Grants**: Always verify user addresses before granting access
- **Public History**: All actions are publicly visible on blockchain
- **No Time-Based Locks**: Contract doesn't implement automatic expiration

## Testing

### Unit Testing with Clarinet

Create a test file `tests/lokko_test.ts`:

```typescript
import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.0.0/index.ts';
import { assertEquals } from 'https://deno.land/std@0.90.0/testing/asserts.ts';

Clarinet.test({
    name: "Can create a new lock",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        
        let block = chain.mineBlock([
            Tx.contractCall('lokko', 'create-lock', [
                types.ascii("Test Lock")
            ], deployer.address)
        ]);
        
        block.receipts[0].result.expectOk().expectUint(1);
    },
});

Clarinet.test({
    name: "Can engage and disengage lock",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        
        let block = chain.mineBlock([
            Tx.contractCall('lokko', 'create-lock', [
                types.ascii("Test Lock")
            ], deployer.address),
            Tx.contractCall('lokko', 'engage-lock', [
                types.uint(1)
            ], deployer.address),
        ]);
        
        block.receipts[1].result.expectOk().expectBool(true);
        
        let statusBlock = chain.mineBlock([
            Tx.contractCall('lokko', 'get-lock-status', [
                types.uint(1)
            ], deployer.address),
        ]);
        
        statusBlock.receipts[0].result.expectOk().expectBool(true);
    },
});

Clarinet.test({
    name: "Can grant and check permissions",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        const wallet1 = accounts.get('wallet_1')!;
        
        let block = chain.mineBlock([
            Tx.contractCall('lokko', 'create-lock', [
                types.ascii("Test Lock")
            ], deployer.address),
            Tx.contractCall('lokko', 'grant-access', [
                types.uint(1),
                types.principal(wallet1.address),
                types.bool(true),
                types.bool(false)
            ], deployer.address),
        ]);
        
        block.receipts[1].result.expectOk().expectBool(true);
        
        let checkBlock = chain.mineBlock([
            Tx.contractCall('lokko', 'can-user-lock', [
                types.uint(1),
                types.principal(wallet1.address)
            ], deployer.address),
        ]);
        
        checkBlock.receipts[0].result.expectOk().expectBool(true);
    },
});
```

### Running Tests

```bash
clarinet test
```

### Integration Testing

Test with frontend application:
```javascript
// Using @stacks/transactions
import { makeContractCall, broadcastTransaction } from '@stacks/transactions';

async function createLock(lockName) {
  const txOptions = {
    contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
    contractName: 'lokko',
    functionName: 'create-lock',
    functionArgs: [stringAsciiCV(lockName)],
    senderKey: privateKey,
    network: new StacksTestnet(),
  };
  
  const transaction = await makeContractCall(txOptions);
  const broadcastResponse = await broadcastTransaction(transaction, network);
  return broadcastResponse;
}
```

## Use Cases

### 1. Smart Home Integration
- Control physical door locks via IoT devices
- Grant temporary access to guests
- Monitor entry/exit history

### 2. Resource Management
- Lock/unlock shared resources in organizations
- Control access to equipment or facilities
- Track usage patterns

### 3. Digital Asset Control
- Gate access to digital content
- Implement paywalls or subscriptions
- Control file or data access

### 4. Multi-Signature Systems
- Require multiple approvals for unlocking
- Implement voting mechanisms
- Create organizational hierarchies

### 5. Time-Based Access (with external oracle)
- Grant access during specific hours
- Implement shift-based permissions
- Create event-based access control

## Roadmap

### Planned Features

- [ ] Time-based lock expiration with Chainlink oracles
- [ ] Multi-signature unlock requirements
- [ ] Lock groups and batch operations
- [ ] Advanced permission templates
- [ ] Lock delegation (temporary permission transfer)
- [ ] Emergency override mechanisms
- [ ] Integration with Stacks NFTs for lock ownership
- [ ] Lock sharing protocols

## Contributing

Contributions are welcome! Please follow these guidelines:

1. **Fork the repository**
2. **Create a feature branch** (`git checkout -b feature/AmazingFeature`)
3. **Write tests** for new functionality
4. **Ensure all tests pass** (`clarinet test`)
5. **Commit changes** (`git commit -m 'Add AmazingFeature'`)
6. **Push to branch** (`git push origin feature/AmazingFeature`)
7. **Open a Pull Request**

### Code Style

- Follow standard Clarity conventions
- Use descriptive variable names
- Comment complex logic
- Keep functions focused and single-purpose