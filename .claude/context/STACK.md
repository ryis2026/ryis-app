# RYIS Technology Stack

## Overview

RYIS is a React Native (Expo) mobile application with a Supabase backend.

## Frontend

### Framework
- **React Native** via **Expo** (managed workflow)
- **TypeScript** for type safety

### UI/Styling
- Component library: TBD (likely Tamagui or NativeWind)
- Design system: Custom RYIS design tokens

### State Management
- **Zustand** for client state
- **TanStack Query** for server state

### Navigation
- **Expo Router** (file-based routing)

### Native Modules (Custom)
Prefix: `ryis-*`
- `ryis-camera` - Camera capture for content creation
- `ryis-pose` - Pose estimation for sports analysis
- `ryis-ml` - On-device ML inference
- `ryis-overlay` - AR overlays for training

## Backend

### Database & Auth
- **Supabase**
  - PostgreSQL database
  - Row-Level Security (RLS) for access control
  - Supabase Auth for authentication
  - Supabase Storage for media
  - Supabase Realtime for live features

### Edge Functions
- **Supabase Edge Functions** (Deno)
- Used for:
  - Age verification
  - Guardian consent processing
  - NIL transaction handling
  - Webhook processing

### External Services
- TBD: Identity verification provider
- TBD: Payment processor (for NIL)
- TBD: Push notification service

## Infrastructure

### Hosting
- **Expo Application Services (EAS)**
  - EAS Build for native builds
  - EAS Submit for app store submission
  - EAS Update for OTA updates

### CI/CD
- **GitHub Actions**
  - CI: lint, typecheck, test, compliance
  - Build: EAS Build triggered on push/tag
  - Deploy: Automated via EAS channels

### Environments

| Environment | Supabase | EAS Channel | Branch |
|-------------|----------|-------------|--------|
| dev | ryis-supabase-dev | dev | dev |
| preview | ryis-supabase-dev | preview | release/* |
| production | ryis-supabase-prd | production | main |

## Development Tools

### Package Manager
- **pnpm** (fast, disk-efficient)

### Code Quality
- **ESLint** - Linting
- **Prettier** - Formatting
- **TypeScript** - Type checking

### Testing
- **Jest** - Unit tests
- **React Native Testing Library** - Component tests
- **Maestro** - E2E tests (mobile)
- **pgTAP** - Database tests

### Local Development
- **Supabase CLI** - Local database
- **Expo Go** - Development builds
- **EAS Development Build** - Custom native modules

## Security

### Authentication
- Supabase Auth with:
  - Email/password
  - Social providers (Google, Apple)
  - Phone OTP

### Authorization
- Row-Level Security (RLS) policies
- Age-tier based access control
- Guardian approval workflows

### Data Protection
- Full `date_of_birth` storage (REV-006)
- PII encryption at rest
- Audit logging for minor interactions

## Compliance Stack

### DS-013 Implementation
- 18 regression tests (T-001 to T-018)
- Age verification at signup
- Guardian linking system
- Cross-age contact controls
- Age-gated feature flags

### Testing Requirements
All compliance tests must pass before merge:
- Age verification (T-001 to T-005)
- Guardian system (T-006 to T-010)
- Profile privacy (T-011 to T-013)
- Cross-age contact (T-014 to T-016)
- Age-gated features (T-017 to T-018)
