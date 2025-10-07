# ProjectHub - Project Management SaaS

A comprehensive multi-tenant Project Management SaaS application built with Ruby on Rails 8.

## Features

### 🏢 Multi-Tenancy
- Organizations as tenants with data isolation
- User-organization relationships
- Subscription-based feature access

### 👥 User Management
- Role-based access control (Admin/Employee)
- Team member invitations via email
- User profile management

### 📋 Project Management
- Create, view, edit, and delete projects
- File uploads and management
- Project status tracking (Planning, Active, On Hold, Completed)
- Due date management
- Project limits based on subscription plan

### 💳 Subscription & Billing
- Stripe integration for secure payments
- Multiple subscription plans:
  - **Free**: 1 project
  - **Premium**: Unlimited projects
- Billing portal integration
- Webhook handling for subscription events

### 🎨 Modern UI
- Bootstrap 5.3.2 responsive design
- Professional dashboard with statistics
- Interactive forms and components

## Quick Start

### Prerequisites
- Ruby 3.4.0
- Rails 8.0.2
- SQLite3 (for development)

### Installation

1. **Clone and setup:**
   ```bash
   cd saas-app
   bundle install
   ```

2. **Database setup:**
   ```bash
   rails db:migrate
   rails db:seed
   ```

3. **Start the server:**
   ```bash
   rails server
   ```

4. **Access the application:**
   - Open http://localhost:3000
   - Login with demo credentials:
     - **Admin**: admin@demo.com / password123
     - **Employee**: employee@demo.com / password123

## Development Setup

The application includes sample data for development:

- **Demo Organization**: "Demo Company" with premium plan
- **Admin User**: Full access to all features
- **Employee User**: Limited access (view/manage projects)
- **Sample Projects**: 3 projects with different statuses

## Architecture

### Models
- `Organization`: Multi-tenant organizations with subscription plans
- `User`: Authentication with Devise + role-based access
- `Project`: Project management with file attachments

### Key Technologies
- **ActsAsTenant**: Multi-tenancy implementation
- **Devise + DeviseInvitable**: Authentication and invitations
- **Stripe**: Payment processing
- **Bootstrap**: UI framework
- **Active Storage**: File management

### Routing Structure
The application uses a clean, semantic routing structure:

```
Authentication (Devise):
  GET    /users/sign_in          # Sign in page
  POST   /users/sign_in          # Sign in action
  DELETE /users/sign_out         # Sign out action
  GET    /users/sign_up          # Registration page

Application Routes:
  GET    /dashboard              # Main dashboard
  GET    /team/members           # Team management
  GET    /team/members/invite    # Invite team members
  GET    /projects               # Project management
  GET    /settings               # Organization settings
  GET    /billing                # Subscription management

Admin Namespace:
  GET    /team/members           # List all team members
  POST   /team/members/send_invitation  # Send invitations
  GET    /team/members/:id       # View member profile
  PATCH  /team/members/:id       # Update member
  DELETE /team/members/:id       # Remove member
```

### Security Features

#### Authentication & Authorization
- **Secure Password Handling**: bcrypt encryption for passwords
- **Session Management**: Devise-based secure sessions
- **CSRF Protection**: Built-in Rails CSRF protection
- **Role-based Access Control**: Admin vs Employee permissions

#### Multi-Tenant Security
- **Data Isolation**: Complete tenant separation using ActsAsTenant
- **Scoped Queries**: All database queries automatically scoped to current organization
- **Permission Checks**: Controller-level permission validation
- **Admin Protection**: Admin-only actions require explicit permission checks

#### Code Examples
```ruby
# Automatic tenant scoping
class ApplicationController < ActionController::Base
  set_current_tenant_through_filter
  before_action :authenticate_user!
  before_action :set_current_organization

  private

  def set_current_organization
    set_current_tenant(current_user&.organization)
  end
end

# Permission system
class Admin::MembersController < ApplicationController
  before_action :require_admin, except: [:show, :edit, :update]
  before_action :check_user_permissions, only: [:edit, :update]

  private

  def require_admin
    redirect_to dashboard_path unless current_user.admin?
  end
end
```

## Configuration

### Environment Variables
For production, set these environment variables:

```env
STRIPE_SECRET_KEY=sk_live_...
STRIPE_PUBLISHABLE_KEY=pk_live_...
STRIPE_WEBHOOK_SECRET=whsec_...
STRIPE_STARTER_PRICE_ID=price_...
STRIPE_PROFESSIONAL_PRICE_ID=price_...
STRIPE_ENTERPRISE_PRICE_ID=price_...
```

### Stripe Setup
1. Create a Stripe account
2. Set up Products and Pricing in Stripe Dashboard
3. Configure webhook endpoints for subscription events
4. Update the environment variables

### Production Deployment

#### Heroku Deployment
```bash
# Create Heroku app
heroku create your-app-name

# Add PostgreSQL addon
heroku addons:create heroku-postgresql:mini

# Set environment variables
heroku config:set RAILS_MASTER_KEY=$(cat config/master.key)
heroku config:set STRIPE_SECRET_KEY=sk_live_...
heroku config:set STRIPE_PUBLISHABLE_KEY=pk_live_...
heroku config:set STRIPE_WEBHOOK_SECRET=whsec_...

# Deploy
git push heroku main
heroku run rails db:migrate
heroku run rails db:seed
```

#### Database Configuration
For production, update `config/database.yml` to use PostgreSQL:

```yaml
production:
  <<: *default
  adapter: postgresql
  url: <%= ENV['DATABASE_URL'] %>
```

#### Security Checklist
- [ ] Set strong `secret_key_base` in credentials
- [ ] Configure SSL/HTTPS for production
- [ ] Set up proper CORS headers
- [ ] Configure rate limiting
- [ ] Enable SQL query logging
- [ ] Set up monitoring and error tracking

## Usage

### Admin Features
- **Dashboard**: Overview of organization statistics
- **Project Management**: Full CRUD operations
- **Team Management**: Invite and manage users
- **Billing**: Manage subscriptions and payments
- **Organization Settings**: Update organization details

### Employee Features
- **Dashboard**: View project statistics
- **Projects**: View and manage assigned projects
- **Profile**: Update personal information

### Project Management
- Create projects with descriptions and due dates
- Upload and manage project files
- Track project status and progress
- Organize by teams and deadlines

## API & Integration

### Webhook Endpoints
```
POST /webhooks/stripe    # Stripe webhook processor
```

### File Upload API
- Supports multiple file formats
- Automatic virus scanning (production)
- Cloud storage integration ready
- File size limits enforced

## Testing

### Run Test Suite
```bash
# Run all tests
rails test

# Run specific test files
rails test test/controllers/dashboard_controller_test.rb
rails test test/models/user_test.rb

# Run with coverage
COVERAGE=true rails test
```

### Test Coverage
- Model validations and associations
- Controller actions and permissions
- Integration tests for user workflows
- System tests for complete features

## Troubleshooting

### Common Issues

**Issue**: `ActsAsTenant::NoTenantSet` error
**Solution**: Ensure user is signed in and has an associated organization

**Issue**: Team member management not working
**Solution**: Check that current user has admin role

**Issue**: Stripe webhooks failing
**Solution**: Verify webhook secret and endpoint URL in Stripe dashboard

**Issue**: File uploads not working
**Solution**: Check Active Storage configuration and disk space

### Debug Commands
```bash
# Check routes
rails routes | grep members

# Console debugging
rails console
> User.count
> Organization.count
> ActsTenant.current_tenant

# Check logs
tail -f log/development.log
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Write tests for your changes
4. Commit your changes (`git commit -m 'Add amazing feature'`)
5. Push to the branch (`git push origin feature/amazing-feature`)
6. Open a Pull Request

### Development Guidelines
- Follow Rails conventions and best practices
- Write tests for all new features
- Update documentation when needed
- Use semantic commit messages
- Ensure code passes all linting checks

---

**Built with ❤️ using Ruby on Rails 8**
