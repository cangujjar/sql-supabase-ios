# SQL Database Management for iOS Agriculture App

This repository contains the complete SQL implementation for an iOS agricultural equipment sharing application built with Supabase as the backend infrastructure. The project demonstrates real-world database design, user authentication, and security policy implementation for a production mobile application.

## Project Context

This collection of SQL scripts was developed to support a farming community iOS app that connects farmers for equipment sharing and agricultural services. The database handles user management, equipment bookings, service requests, and review systems while maintaining strict data security through Row Level Security (RLS) policies.

## Backend Architecture

The application leverages Supabase's PostgreSQL database with custom functions, triggers, and security policies to create a robust backend that seamlessly integrates with the iOS frontend. Key database operations include user authentication workflows, dynamic data synchronization, and complex relationship management between farmers, equipment, and booking requests.

## Folder Structure

### `/Queries`
Contains production SQL scripts that power the core functionality of the iOS application:

- **`Auth.sql`** - Initial authentication setup with user registration triggers and security policies
- **`Auth_Fixes.sql`** - Enhanced authentication with error handling and data integrity improvements
- **`FixUsersTable.sql`** - User table schema updates and test data population
- **`UpdateUserPolicies.sql`** - Security policy refinements for user data access
- **`VerifyUserTable.sql`** - Complete user table creation with triggers and indexing
- **`VerifyRequestsTable.sql`** - Equipment sharing request system implementation

### `/Screenshots(Supabase)`
Visual documentation of the Supabase dashboard showing:

- Database table structures and relationships
- Real-time data as it appears in the production environment
- Query execution results and performance metrics

## Skills Demonstrated

**Database Design & Management**
- PostgreSQL schema design with complex relationships
- Data integrity enforcement through constraints and triggers
- Performance optimization with strategic indexing

**Security Implementation**
- Row Level Security (RLS) policy creation and management
- User authentication integration with Supabase Auth
- Fine-grained access control for multi-user applications

**Backend Integration**
- Seamless mobile app backend development
- Real-time data synchronization between iOS and database
- Production-ready error handling and data validation

**Supabase Expertise**
- Advanced Supabase feature utilization
- Custom PostgreSQL function development
- Authentication trigger implementation for automatic user provisioning

This project showcases practical experience in building scalable database solutions for mobile applications, with particular strength in security-first design and real-world production deployment considerations.
