# PlantCare - Digital Garden Management Platform

A blockchain-based platform built on Stacks that enables gardeners to register their plants, track care activities, share gardening tips, and earn rewards through the PlantCare Growth Token (PGT) ecosystem.

## Overview

PlantCare combines garden management with a tokenized reward system, incentivizing responsible plant care and knowledge sharing through on-chain activity tracking and milestone achievements.

## Features

### 🌱 Plant Registry
- **Plant Registration**: Add plants with detailed profiles including name, species, type, and care difficulty
- **Health Tracking**: Monitor and update plant health status
- **Care History**: Maintain complete watering and care records
- **Multi-Plant Support**: Manage entire gardens under a single profile
- **Plant Types**: Support for succulents, flowering plants, herbs, trees, and vines

### 📊 Care Activity Tracking
- **Care Logging**: Record care activities (watering, pruning, repotting, fertilizing)
- **Automated Watering Logs**: Track last watered date automatically
- **Activity Notes**: Add custom observations for each care session
- **Historical Records**: Maintain complete care history on-chain

### 💡 Community Knowledge Sharing
- **Garden Tips**: Share care advice for specific plants
- **Tip Categories**: Organize tips by watering, lighting, soil, or pest management
- **Helpful Voting**: Track community validation through votes
- **Expert Recognition**: Build reputation through tip sharing

### 🪙 Token Rewards (PGT)
PlantCare Growth Token incentivizes active gardening with automatic rewards:
- **Care Activity Rewards**: 1.5 PGT per logged care activity
- **Tip Sharing Rewards**: 2.5 PGT per garden tip shared
- **Milestone Rewards**: 7 PGT for achievement unlocks

**Token Details:**
- Name: PlantCare Growth Token
- Symbol: PGT
- Decimals: 6
- Max Supply: 25,000 PGT (25,000,000,000 micro-tokens)

### 🏆 Milestones & Achievements
Unlock special rewards by reaching gardening milestones:
- **Caretaker-15**: Complete 15 care activities
- **Green-Thumb-5**: Register 5 or more plants

### 👤 Gardener Profiles
- Custom usernames
- Garden type classification (indoor, outdoor, balcony, greenhouse)
- Plant ownership count
- Total care activities
- Tips shared tracking
- Gardener level progression (based on plant care difficulty)
- Join date tracking

## Contract Architecture

### Data Structures

#### Gardener Profiles
```clarity
{
  username: (string-ascii 24),
  garden-type: (string-ascii 12),
  plants-owned: uint,
  care-logs: uint,
  tips-shared: uint,
  gardener-level: uint,
  join-date: uint
}
```

#### Plant Registry
```clarity
{
  plant-name: (string-ascii 32),
  species: (string-ascii 24),
  plant-type: (string-ascii 12),
  care-difficulty: uint,
  owner: principal,
  plant-age-days: uint,
  last-watered: uint,
  healthy: bool
}
```

#### Care Logs
```clarity
{
  plant-id: uint,
  gardener: principal,
  activity: (string-ascii 12),
  notes: (string-ascii 64),
  care-date: uint
}
```

#### Garden Tips
```clarity
{
  tip-text: (string-ascii 128),
  tip-category: (string-ascii 12),
  helpful-votes: uint,
  tip-date: uint
}
```

## Public Functions

### Plant Management

#### `add-plant`
```clarity
(add-plant 
  (plant-name (string-ascii 32))
  (species (string-ascii 24))
  (plant-type (string-ascii 12))
  (care-difficulty uint)
  (plant-age-days uint))
```
Registers a new plant and returns the plant ID. Creates gardener profile if first plant.

**Care Difficulty Scale**: 1 (easiest) to 5 (most challenging)

**Plant Types:** "succulent", "flowering", "herb", "tree", "vine"

#### `update-plant-health`
```clarity
(update-plant-health (plant-id uint) (healthy bool))
```
Updates a plant's health status. Only callable by plant owner.

### Activity Tracking

#### `log-care`
```clarity
(log-care
  (plant-id uint)
  (activity (string-ascii 12))
  (notes (string-ascii 64)))
```
Logs a care activity and awards 1.5 PGT. Updates gardener level based on plant difficulty. Automatically updates `last-watered` timestamp for watering activities.

**Activity Types:** "watering", "pruning", "repotting", "fertilizing"

### Community Features

#### `share-tip`
```clarity
(share-tip
  (plant-id uint)
  (tip-text (string-ascii 128))
  (tip-category (string-ascii 12)))
```
Shares a garden tip for a specific plant and awards 2.5 PGT. One tip per plant per gardener.

**Tip Categories:** "watering", "lighting", "soil", "pests"

### Profile & Rewards

#### `update-username`
```clarity
(update-username (new-username (string-ascii 24)))
```
Updates the gardener's display username.

#### `claim-milestone`
```clarity
(claim-milestone (milestone (string-ascii 12)))
```
Claims a milestone achievement and awards 7 PGT. Can only be claimed once per milestone.

**Available Milestones:**
- "caretaker-15" - Requires 15+ care activities
- "green-thumb-5" - Requires 5+ registered plants

## Read-Only Functions

### Token Information
- `get-name()` - Returns token name
- `get-symbol()` - Returns token symbol
- `get-decimals()` - Returns token decimals
- `get-balance(principal)` - Returns token balance for an address

### Profile Queries
- `get-gardener-profile(principal)` - Returns gardener profile data
- `get-plant(uint)` - Returns plant profile by ID
- `get-care-log(uint)` - Returns care log by ID
- `get-garden-tip(uint, principal)` - Returns tip by plant ID and tip-giver
- `get-milestone(principal, string-ascii)` - Returns milestone achievement data

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | err-owner-only | Function restricted to contract owner |
| u101 | err-not-found | Resource not found |
| u102 | err-already-exists | Resource already exists |
| u103 | err-unauthorized | Caller not authorized |
| u104 | err-invalid-input | Invalid input parameters |

## Usage Examples

### Register Your First Plant
```clarity
(contract-call? .plantcare add-plant 
  "Monstera Deliciosa" 
  "Monstera deliciosa" 
  "vine" 
  u2 
  u180)
```

### Log a Care Activity
```clarity
(contract-call? .plantcare log-care 
  u1 
  "watering" 
  "Soil was dry, watered thoroughly")
```

### Share a Garden Tip
```clarity
(contract-call? .plantcare share-tip 
  u1 
  "Water when top 2 inches of soil are dry. Mist leaves weekly for humidity." 
  "watering")
```

### Update Plant Health Status
```clarity
(contract-call? .plantcare update-plant-health u1 false)
```

### Claim a Milestone
```clarity
(contract-call? .plantcare claim-milestone "caretaker-15")
```

### Update Your Username
```clarity
(contract-call? .plantcare update-username "GreenThumbGuru")
```

## Tokenomics

### Reward Distribution
- **Care Activities**: Consistent rewards for daily plant maintenance (1.5 PGT)
- **Tip Sharing**: Higher rewards for community knowledge contribution (2.5 PGT)
- **Milestones**: Bonus rewards for long-term commitment (7 PGT)

### Gardener Level Progression
Gardener levels increase based on plant care difficulty:
- Every 10 difficulty points = +1 level
- Higher difficulty plants contribute more to leveling
- Example: Caring for a difficulty 5 plant = +0.5 levels per activity
- Levels serve as reputation indicators in the community

## Garden Type Classifications

Set your garden type to connect with similar gardeners:
- **Indoor**: Houseplants and indoor cultivation
- **Outdoor**: Traditional gardens and landscaping
- **Balcony**: Container and small-space gardening
- **Greenhouse**: Controlled environment cultivation

## Care Difficulty Rating System

Plants are rated 1-5 based on care requirements:
- **1 - Easy**: Forgiving plants, minimal care (e.g., pothos, snake plant)
- **2 - Beginner**: Regular watering, flexible conditions (e.g., monstera, ferns)
- **3 - Moderate**: Specific needs, consistent care (e.g., orchids, citrus trees)
- **4 - Advanced**: Precise conditions, experienced required (e.g., bonsai, carnivorous plants)
- **5 - Expert**: Demanding care, specific expertise (e.g., rare tropicals, grafted varieties)

## Security Considerations

1. **Ownership Verification**: All plant modifications require owner authorization
2. **Health Status Control**: Only owners can update their plant health
3. **Input Validation**: All inputs validated for non-zero values and proper lengths
4. **Difficulty Range**: Care difficulty restricted to 1-5 range
5. **Supply Cap**: Token minting limited to 25,000 PGT maximum
6. **Milestone Protection**: One-time milestone claims prevent double-claiming
7. **Tip Uniqueness**: One tip per plant per gardener prevents spam

## Smart Contract Features

### Automatic Watering Tracking
When logging a "watering" activity, the contract automatically:
- Updates the `last-watered` timestamp
- Enables watering schedule monitoring
- Helps prevent over/under-watering

### Dynamic Level Progression
Gardener levels increase based on plant difficulty:
- Caring for challenging plants accelerates progression
- Rewards expertise and dedication
- Creates natural skill-based ranking

### Community Validation
Garden tips include helpful voting system:
- Track community validation (votes stored on-chain)
- Build reputation through quality contributions
- Surface best practices through social proof

## Development Roadmap

### Potential Enhancements
- **Social Features**: Garden tours, plant swaps, community events
- **NFT Integration**: Plant profile NFTs with growth tracking
- **Reward Marketplace**: Exchange PGT for seeds, supplies, consultations
- **Disease Detection**: Image analysis integration
- **Watering Reminders**: Automated notifications based on plant needs
- **Growing Zones**: Location-based plant recommendations
- **Seasonal Guides**: Time-appropriate care suggestions
- **Expert Verification**: Certified horticulturist accounts
- **Plant Identification**: AI-powered species recognition
- **Growth Metrics**: Track plant size, leaf count, flowering

## Best Practices

### For Gardeners
1. Register plants immediately after acquisition
2. Log care activities consistently for accurate tracking
3. Update health status when issues arise
4. Share tips based on personal experience
5. Set accurate care difficulty ratings

### For Developers
1. Validate all inputs before contract interaction
2. Handle error cases appropriately
3. Monitor token supply limits
4. Cache read-only calls for efficiency
5. Use block height for accurate timestamps

## Integration Guide

### Reading Plant Data
```clarity
;; Get plant information
(contract-call? .plantcare get-plant u1)

;; Get gardener profile
(contract-call? .plantcare get-gardener-profile 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Check token balance
(contract-call? .plantcare get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Monitoring Care Activities
```clarity
;; Get specific care log
(contract-call? .plantcare get-care-log u5)

;; Check if milestone claimed
(contract-call? .plantcare get-milestone 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
  "caretaker-15")
```

## License

This smart contract is provided as-is for the Stacks blockchain ecosystem.

## Contributing

Contributions welcome! Please ensure all changes maintain backward compatibility and include appropriate test coverage.

---

**Built with 🌿 for the gardening community on Stacks**
