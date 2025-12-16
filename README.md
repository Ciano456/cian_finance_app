# Intelligent Invoice Validation and Reporting System

This project is a Ruby on Rails web application developed as part of my final year modeule, cloud computing.   
The system is designed to simulate an internal finance tool used to manage customers, invoices, validation checks, and reporting.

The focus of the project is not only functionality, but also software quality, security, testing, and deployment practices.

---

## Features

- Secure login system
- Customer management (CRUD)
- Invoice management (CRUD)
- Invoice Picker for monthly invoice selection
- Invoice validation with error summaries
- KPI and finance report generation
- Downloadable reports section
- Admin-style dashboard with charts
- Responsive Tailwind UI
- Automated testing and CI pipeline

---

## Technology Stack

- **Ruby on Rails 8**
- **PostgreSQL**
- **Tailwind CSS**
- **Chart.js**
- **GitHub Actions**
- **AWS EC2 (deployment testing)**

---

## System Workflow

1. User logs into the system
2. Customers are created and managed
3. Invoices are created and linked to customers
4. Invoices are reviewed using the Invoice Picker
5. Selected invoices are validated for errors
6. KPI and finance reports are generated
7. Reports are available for download in the Reports section

This workflow reflects how internal finance teams typically validate and review monthly billing data before approval.

---

## Authentication

Authentication is intentionally kept simple for academic purposes.

A temporary admin user is configured in the application to allow access to the system without external authentication services.

---

## Continuous Integration (CI)

This project uses **GitHub Actions** to automatically validate code quality and security on every push and pull request.

The CI pipeline performs the following checks:

- Runs the full Rails test suite
- Scans the application for security vulnerabilities using **Brakeman**
- Checks Ruby gem dependencies using **Bundler-Audit**
- Lints Ruby code using **RuboCop**
- Audits JavaScript and GitHub Actions dependencies

This ensures the application remains stable and secure as changes are introduced.

---

## Dependency Management

**Dependabot** is enabled for this repository.

It automatically:
- Checks Ruby gem dependencies weekly
- Checks GitHub Actions versions weekly
- Opens pull requests when updates or security patches are available

This reduces the risk of outdated or vulnerable dependencies.

---

## Testing

The application includes controller tests to validate core functionality such as:

- Authentication enforcement
- Invoice access control
- Dashboard access
- Validation workflows

Tests are run automatically as part of the CI pipeline.

---

## Deployment

The application is designed to be deployable on a Linux-based cloud server.

During development, the project was tested on:
- **AWS EC2**
- **Amazon Linux**
- **PostgreSQL**
- **Rails production environment**

The EC2 instance can be started and stopped as required to control costs.  
Environment variables are used to configure database access securely.

---

## Project Structure

- `app/controllers` – Application logic and request handling
- `app/models` – Database models and associations
- `app/views` – Tailwind-styled UI views
- `app/services` – Business logic and reporting services
- `config/routes.rb` – Application routing
- `test/` – Automated tests
- `.github/workflows` – CI configuration

---

## Limitations and Future Improvements

- Authentication is basic and intended for demonstration purposes
- Reports are generated as simple Excel files
- Role-based permissions could be expanded further
- A full audit log could be added for invoice changes
- Deployment could be fully automated using Docker or Kamal

These improvements were considered but were outside the scope of this project.

---

## How to Run Locally

```bash
bundle install
bundle exec rake db:create db:migrate db:seed
bundle exec rails server