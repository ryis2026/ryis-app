// Jest setup file
// This runs before each test file

// Mock expo modules that aren't available in test environment
jest.mock('expo-router', () => ({
  useRouter: () => ({
    push: jest.fn(),
    replace: jest.fn(),
    back: jest.fn(),
  }),
  useLocalSearchParams: () => ({}),
  useSegments: () => [],
  Link: 'Link',
}));

// Mock Supabase client
jest.mock('@supabase/supabase-js', () => ({
  createClient: jest.fn(() => ({
    from: jest.fn(() => ({
      select: jest.fn().mockReturnThis(),
      insert: jest.fn().mockReturnThis(),
      update: jest.fn().mockReturnThis(),
      delete: jest.fn().mockReturnThis(),
      eq: jest.fn().mockReturnThis(),
      single: jest.fn(),
    })),
    auth: {
      signUp: jest.fn(),
      signInWithPassword: jest.fn(),
      signOut: jest.fn(),
      getSession: jest.fn(),
      onAuthStateChange: jest.fn(() => ({
        data: { subscription: { unsubscribe: jest.fn() } },
      })),
    },
  })),
}));

// Global test utilities
global.testUtils = {
  // Create a mock user with specific age tier
  createMockUser: (ageTier = 'ADULT', overrides = {}) => ({
    id: 'test-user-id',
    email: 'test@ryis.ai',
    age_tier: ageTier,
    date_of_birth: '2000-01-01',
    created_at: new Date().toISOString(),
    ...overrides,
  }),

  // Create a mock minor user
  createMockMinor: (age = 14, overrides = {}) => {
    const dob = new Date();
    dob.setFullYear(dob.getFullYear() - age);
    const tier = age < 16 ? 'MINOR_RESTRICTED' : 'MINOR_STANDARD';
    return {
      id: `test-minor-${age}`,
      email: `minor${age}@test.ryis.ai`,
      age_tier: tier,
      date_of_birth: dob.toISOString().split('T')[0],
      ...overrides,
    };
  },

  // Create a mock guardian link
  createMockGuardianLink: (guardianId, minorId, overrides = {}) => ({
    id: 'test-link-id',
    guardian_id: guardianId,
    minor_id: minorId,
    status: 'active',
    created_at: new Date().toISOString(),
    ...overrides,
  }),
};

// Silence console during tests (optional, comment out for debugging)
// global.console = {
//   ...console,
//   log: jest.fn(),
//   debug: jest.fn(),
//   info: jest.fn(),
//   warn: jest.fn(),
// };
