import { execSync } from 'child_process'

// Re-seed the database before every test run so tests always start from a clean state.
export function setup() {
  execSync('npm run seed', { stdio: 'inherit', cwd: process.cwd() })
}
