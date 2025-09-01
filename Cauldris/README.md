# 🧙‍♂️ Cauldris - Magical Potion Brewing Guild

## Overview

Cauldris is a decentralized smart contract that creates a magical guild system for potion brewing on the Stacks blockchain. Master alchemists can submit brewing recipes, essence patrons can sponsor the brewing process, and both parties benefit from successful potion completion through a mystical economy.

## 🌟 Features

- **Recipe Submission**: Master alchemists can submit new potion recipes with custom parameters
- **Patronage System**: Essence patrons can sponsor recipe brewing for profit
- **Time-Based Brewing**: Recipes require specific brewing periods measured in "moons" (blocks)
- **Mystical Economy**: Built-in token system using "Mystical Essence" for all transactions
- **Status Tracking**: Real-time brewing status monitoring
- **Profit Sharing**: Automated distribution of brewing rewards

## 🏗️ Architecture

### Data Structures

#### Cauldris Recipes Map
```clarity
cauldris-recipes: {
  recipe-id: uint
} -> {
  master-alchemist: principal,      // Recipe creator
  essence-patron: optional principal, // Brewing sponsor
  ingredient-cost: uint,            // Cost to start brewing
  wisdom-fee: uint,                 // Percentage fee for completion
  brewing-moons: uint,              // Required brewing time in blocks
  cauldron-ignition: optional uint, // Block when brewing started
  brewing-status: string-ascii      // Current status
}
```

#### Mystical Vaults Map
```clarity
mystical-vaults: principal -> uint  // User's mystical essence balance
```

### Brewing Status Flow
1. **AWAITING_PATRON** → Recipe submitted, waiting for sponsor
2. **BUBBLING** → Actively brewing, timer started
3. **MASTERED** → Brewing complete, rewards distributed

## 🔮 Functions

### Public Functions

#### `submit-recipe`
```clarity
(submit-recipe (ingredient-cost uint) (wisdom-fee uint) (brewing-moons uint))
```
Creates a new potion recipe in the guild.

**Parameters:**
- `ingredient-cost`: Amount of mystical essence required to begin brewing
- `wisdom-fee`: Percentage fee (0-100) paid to patron upon completion
- `brewing-moons`: Number of blocks required for brewing

**Returns:** Recipe ID on success

**Requirements:**
- None (any principal can submit recipes)

#### `sponsor-brewing`
```clarity
(sponsor-brewing (recipe-id uint))
```
Sponsors a recipe's brewing process by providing mystical essence.

**Parameters:**
- `recipe-id`: ID of the recipe to sponsor

**Returns:** `true` on success

**Requirements:**
- Recipe must not already have a patron
- Caller must have sufficient mystical essence
- Recipe must be in "AWAITING_PATRON" status

**Effects:**
- Transfers ingredient cost from patron to master alchemist
- Starts brewing timer
- Updates status to "BUBBLING"

#### `complete-brewing`
```clarity
(complete-brewing (recipe-id uint))
```
Completes the brewing process and distributes rewards.

**Parameters:**
- `recipe-id`: ID of the recipe to complete

**Returns:** `true` on success

**Requirements:**
- Only the master alchemist can complete their own recipes
- Recipe must be "BUBBLING"
- Sufficient brewing time must have passed
- Alchemist must have enough essence for wisdom payment

**Effects:**
- Calculates and transfers wisdom payment to patron
- Updates status to "MASTERED"
- Deducts wisdom payment from alchemist's vault

### Read-Only Functions

#### `get-recipe-details`
```clarity
(get-recipe-details (recipe-id uint))
```
Retrieves complete details for a specific recipe.

#### `get-essence-balance`
```clarity
(get-essence-balance (alchemist principal))
```
Returns the mystical essence balance for any principal.

#### `get-total-recipes`
```clarity
(get-total-recipes)
```
Returns the total number of recipes submitted to the guild.

## 💰 Economics

### Revenue Model
The Cauldris system operates on a profit-sharing model:

1. **Patron Investment**: Patrons pay the `ingredient-cost` upfront
2. **Alchemist Payment**: Upon completion, alchemists pay `ingredient-cost + (ingredient-cost * wisdom-fee / 100)`
3. **Patron Profit**: Patrons receive the wisdom payment, earning the percentage fee as profit

### Example Transaction
- Recipe: 1000 essence ingredient cost, 20% wisdom fee, 100 block brewing time
- Patron sponsors: Pays 1000 essence
- After 100 blocks, alchemist completes: Pays 1200 essence
- Patron receives: 1200 essence (200 essence profit)

## 🚨 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-MASTER-ALCHEMIST | Only recipe creator can complete brewing |
| u101 | ERR-RECIPE-ALREADY-SPONSORED | Recipe already has a patron |
| u102 | ERR-INSUFFICIENT-MYSTICAL-ESSENCE | Not enough essence in vault |
| u103 | ERR-BREW-NOT-BUBBLING | Recipe not in correct status |
| u104 | ERR-POTION-NOT-READY | Brewing time requirement not met |

## 🎯 Use Cases

### For Master Alchemists
- Submit innovative potion recipes
- Receive upfront funding for ingredient costs
- Earn reputation through successful brewing
- Access to mystical essence without initial investment

### For Essence Patrons
- Invest in promising potion recipes
- Earn returns through wisdom fees
- Support the magical community
- Diversify mystical essence holdings

### For the Guild
- Facilitates knowledge sharing between alchemists
- Creates economic incentives for innovation
- Builds a decentralized repository of magical knowledge
- Establishes trust through smart contract automation

## 🛠️ Development

### Prerequisites
- Stacks blockchain environment
- Clarity smart contract development tools
- Understanding of Stacks transactions and principals

### Deployment
1. Deploy the contract to Stacks blockchain
2. Initialize mystical essence balances for participants
3. Begin accepting recipe submissions

### Testing Scenarios
1. **Recipe Lifecycle**: Submit → Sponsor → Complete
2. **Error Handling**: Test all error conditions
3. **Economic Validation**: Verify correct essence transfers
4. **Time Constraints**: Test brewing duration requirements

## 🔐 Security Considerations

- **Overflow Protection**: All arithmetic operations use safe Clarity functions
- **Access Control**: Only recipe creators can complete their own brewing
- **State Validation**: Comprehensive status and balance checks
- **Reentrancy Safe**: No external calls that could cause reentrancy issues

