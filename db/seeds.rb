# db/seeds.rb
# Complete seed data for CleanBooking App

puts " Starting CleanBooking App Seeding..."

# Create test tenant if it doesn't exist
begin
  Apartment::Tenant.create('test') unless Apartment.tenant_names.include?('test')
  puts "Test tenant created or already exists"
rescue Apartment::TenantExists
  puts "Test tenant already exists"
end

# Switch to test tenant and create comprehensive data
Apartment::Tenant.switch('test') do
  puts "\n Creating packages..."

  # Create packages
  starter = Package.find_or_create_by!(name: "Starter") do |p|
    p.description = "Perfect for small cleaning businesses just getting started"
    p.price = 29.00
    p.duration = "month"
    p.status = "active"
    p.is_featured = false
    p.stripe_product_id = "prod_starter_monthly"
    p.feature_matrix = {
      service_limit: 50, blog_limit: 10, project_limit: 25,
      team_member_limit: 3, cleaners_limit: 3, storage_limit: "2 GB",
      custom_domain: false, multiple_theme: false, support: "email",
      qr_code: false, facebook_pixel: false, google_analytics: false
    }
  end

  pro = Package.find_or_create_by!(name: "Professional") do |p|
    p.description = "Ideal for growing cleaning companies with multiple cleaners"
    p.price = 79.00
    p.duration = "month"
    p.status = "active"
    p.is_featured = true
    p.stripe_product_id = "prod_professional_monthly"
    p.feature_matrix = {
      service_limit: 200, blog_limit: 50, project_limit: 100,
      team_member_limit: 10, cleaners_limit: 10, storage_limit: "10 GB",
      custom_domain: true, multiple_theme: true, support: "priority",
      qr_code: true, facebook_pixel: true, google_analytics: false
    }
  end

  puts "Packages created"

  # Create test agency
  puts "\n🏢 Creating test agency..."
  test_agency = Agency.find_or_create_by!(subdomain: "test") do |a|
    a.name = "Test Cleaning Agency"
    a.owner_email = "test@mail.com"
    a.contact_phone = "+1-555-0123"
    a.timezone = "America/Phoenix"
    a.subscription_status = "active"
    a.stripe_customer_id = "cus_test_agency"
    a.stripe_subscription_id = "sub_test_agency"
    a.package = pro
  end

  puts "Test agency created"

  # Create services
  puts "\n Creating services..."
  services = [
    {
      name: "Regular House Cleaning",
      description: "Standard house cleaning service",
      price: 120.00,
      base_duration: 120,
      pricing_model: "fixed",
      active: true,
      category: "Cleaning"
    },
    {
      name: "Deep Cleaning",
      description: "Thorough deep cleaning service",
      price: 200.00,
      base_duration: 180,
      pricing_model: "fixed",
      active: true,
      category: "Cleaning"
    },
    {
      name: "Move-in/Move-out Cleaning",
      description: "Comprehensive cleaning for moving",
      price: 250.00,
      base_duration: 240,
      pricing_model: "fixed",
      active: true,
      category: "Specialty"
    }
  ]

  created_services = []
  services.each do |service_data|
    service = Service.find_or_create_by!(name: service_data[:name], agency: test_agency) do |s|
      s.description = service_data[:description]
      s.price = service_data[:price]
      s.base_duration = service_data[:base_duration]
      s.pricing_model = service_data[:pricing_model]
      s.active = service_data[:active]
      s.category = service_data[:category]
    end
    created_services << service
  end

  puts "Services created"

  # Create cleaners
  puts "\n👥 Creating cleaners..."
  cleaners = [
    { first_name: "Sarah", last_name: "Johnson", email: "sarah@test.com", phone: "+1-555-0101" },
    { first_name: "Mike", last_name: "Davis", email: "mike@test.com", phone: "+1-555-0102" },
    { first_name: "Lisa", last_name: "Wilson", email: "lisa@test.com", phone: "+1-555-0103" }
  ]

  created_cleaners = []
  cleaners.each do |cleaner_data|
    cleaner = Cleaner.find_or_create_by!(email: cleaner_data[:email]) do |c|
      c.agency = test_agency
      c.first_name = cleaner_data[:first_name]
      c.last_name = cleaner_data[:last_name]
      c.phone = cleaner_data[:phone]
      c.status = "active"
      c.password = "password123"
      c.password_confirmation = "password123"
    end
    created_cleaners << cleaner
  end

  puts "Cleaners created"

  # Create customer insights data
  puts "\n👥 Creating customers with different booking patterns..."

  # 1. RECURRING CUSTOMERS (multiple bookings, recent activity)
  puts " Creating recurring customers..."
  recurring_customers = [
    { first_name: "John", last_name: "Smith", email: "john.smith@email.com", phone: "+1-555-0201" },
    { first_name: "Mary", last_name: "Johnson", email: "mary.johnson@email.com", phone: "+1-555-0202" },
    { first_name: "David", last_name: "Brown", email: "david.brown@email.com", phone: "+1-555-0203" },
    { first_name: "Jennifer", last_name: "Davis", email: "jennifer.davis@email.com", phone: "+1-555-0204" },
    { first_name: "Robert", last_name: "Wilson", email: "robert.wilson@email.com", phone: "+1-555-0205" },
    { first_name: "Linda", last_name: "Taylor", email: "linda.taylor@email.com", phone: "+1-555-0206" },
    { first_name: "Michael", last_name: "Anderson", email: "michael.anderson@email.com", phone: "+1-555-0207" },
    { first_name: "Patricia", last_name: "Thomas", email: "patricia.thomas@email.com", phone: "+1-555-0208" }
  ]

  recurring_customers.each do |customer_data|
    customer = Customer.find_or_create_by!(email: customer_data[:email]) do |c|
      c.agency = test_agency
      c.first_name = customer_data[:first_name]
      c.last_name = customer_data[:last_name]
      c.phone = customer_data[:phone]
      c.active = true
      c.password = "password123"
      c.password_confirmation = "password123"
      c.created_at = rand(30..90).days.ago
    end

    # Create 2-4 bookings for each recurring customer
    num_bookings = rand(2..4)
    num_bookings.times do |i|
      booking_date = if i == 0
        # First booking: recent (within last 30 days)
        rand(1..30).days.ago
      else
        # Subsequent bookings: spread over time
        rand(1..60).days.ago
      end

      Booking.find_or_create_by!(
        customer: customer,
        scheduled_date: booking_date
      ) do |b|
        b.agency = test_agency
        b.service = created_services.sample
        b.cleaner = created_cleaners.sample
        b.status = "completed"
        b.total_price = rand(100..250)
        b.frequency_of_service = "weekly"
        b.type_of_service = "regular"
        b.total_sq_ft = rand(1000..3000).to_s
        b.total_bedrooms = rand(2..5).to_s
        b.total_bathrooms = rand(2..4).to_s
        b.dirt_code = "medium"
      end
    end
  end

  # 2. FIRST-TIME CLIENTS (single booking, recent)
  puts " Creating first-time clients..."
  first_time_customers = [
    { first_name: "Amanda", last_name: "Garcia", email: "amanda.garcia@email.com", phone: "+1-555-0301" },
    { first_name: "Christopher", last_name: "Martinez", email: "christopher.martinez@email.com", phone: "+1-555-0302" },
    { first_name: "Jessica", last_name: "Robinson", email: "jessica.robinson@email.com", phone: "+1-555-0303" },
    { first_name: "Daniel", last_name: "Clark", email: "daniel.clark@email.com", phone: "+1-555-0304" },
    { first_name: "Ashley", last_name: "Rodriguez", email: "ashley.rodriguez@email.com", phone: "+1-555-0305" },
    { first_name: "Matthew", last_name: "Lewis", email: "matthew.lewis@email.com", phone: "+1-555-0306" },
    { first_name: "Nicole", last_name: "Lee", email: "nicole.lee@email.com", phone: "+1-555-0307" },
    { first_name: "Andrew", last_name: "Walker", email: "andrew.walker@email.com", phone: "+1-555-0308" },
    { first_name: "Samantha", last_name: "Hall", email: "samantha.hall@email.com", phone: "+1-555-0309" },
    { first_name: "Joshua", last_name: "Allen", email: "joshua.allen@email.com", phone: "+1-555-0310" }
  ]

  first_time_customers.each do |customer_data|
    customer = Customer.find_or_create_by!(email: customer_data[:email]) do |c|
      c.agency = test_agency
      c.first_name = customer_data[:first_name]
      c.last_name = customer_data[:last_name]
      c.phone = customer_data[:phone]
      c.active = true
      c.password = "password123"
      c.password_confirmation = "password123"
      c.created_at = rand(1..30).days.ago
    end

    # Create single booking (recent)
    Booking.find_or_create_by!(
      customer: customer,
      scheduled_date: rand(1..30).days.ago
    ) do |b|
      b.agency = test_agency
      b.service = created_services.sample
      b.cleaner = created_cleaners.sample
      b.status = "completed"
      b.total_price = rand(100..250)
      b.frequency_of_service = "one-time"
      b.type_of_service = "regular"
      b.total_sq_ft = rand(1000..3000).to_s
      b.total_bedrooms = rand(2..5).to_s
      b.total_bathrooms = rand(2..4).to_s
      b.dirt_code = "medium"
    end
  end

  # 3. CHURNED CUSTOMERS (multiple bookings, but last booking > 90 days ago)
  puts " Creating churned customers..."
  churned_customers = [
    { first_name: "Kevin", last_name: "Young", email: "kevin.young@email.com", phone: "+1-555-0401" },
    { first_name: "Stephanie", last_name: "King", email: "stephanie.king@email.com", phone: "+1-555-0402" },
    { first_name: "Brian", last_name: "Wright", email: "brian.wright@email.com", phone: "+1-555-0403" },
    { first_name: "Laura", last_name: "Lopez", email: "laura.lopez@email.com", phone: "+1-555-0404" },
    { first_name: "Steven", last_name: "Hill", email: "steven.hill@email.com", phone: "+1-555-0405" },
    { first_name: "Michelle", last_name: "Scott", email: "michelle.scott@email.com", phone: "+1-555-0406" },
    { first_name: "Timothy", last_name: "Green", email: "timothy.green@email.com", phone: "+1-555-0407" },
    { first_name: "Emily", last_name: "Adams", email: "emily.adams@email.com", phone: "+1-555-0408" },
    { first_name: "Kenneth", last_name: "Baker", email: "kenneth.baker@email.com", phone: "+1-555-0409" },
    { first_name: "Angela", last_name: "Gonzalez", email: "angela.gonzalez@email.com", phone: "+1-555-0410" },
    { first_name: "Edward", last_name: "Nelson", email: "edward.nelson@email.com", phone: "+1-555-0411" },
    { first_name: "Helen", last_name: "Carter", email: "helen.carter@email.com", phone: "+1-555-0412" }
  ]

  churned_customers.each do |customer_data|
    customer = Customer.find_or_create_by!(email: customer_data[:email]) do |c|
      c.agency = test_agency
      c.first_name = customer_data[:first_name]
      c.last_name = customer_data[:last_name]
      c.phone = customer_data[:phone]
      c.active = false # Mark as inactive
      c.password = "password123"
      c.password_confirmation = "password123"
      c.created_at = rand(120..180).days.ago
    end

    # Create 2-3 bookings, but last one > 90 days ago
    num_bookings = rand(2..3)
    num_bookings.times do |i|
      booking_date = if i == num_bookings - 1
        # Last booking: > 90 days ago (churned)
        rand(91..150).days.ago
      else
        # Earlier bookings: spread over time
        rand(120..200).days.ago
      end

      Booking.find_or_create_by!(
        customer: customer,
        scheduled_date: booking_date
      ) do |b|
        b.agency = test_agency
        b.service = created_services.sample
        b.cleaner = created_cleaners.sample
        b.status = "completed"
        b.total_price = rand(100..250)
        b.frequency_of_service = "weekly"
        b.type_of_service = "regular"
        b.total_sq_ft = rand(1000..3000).to_s
        b.total_bedrooms = rand(2..5).to_s
        b.total_bathrooms = rand(2..4).to_s
        b.dirt_code = "medium"
      end
    end
  end

  # 4. QUALIFIED LEADS (customers with recent activity but not enough for recurring)
  puts " Creating qualified leads..."
  qualified_leads = [
    { first_name: "Rebecca", last_name: "Mitchell", email: "rebecca.mitchell@email.com", phone: "+1-555-0501" },
    { first_name: "Thomas", last_name: "Perez", email: "thomas.perez@email.com", phone: "+1-555-0502" },
    { first_name: "Sharon", last_name: "Roberts", email: "sharon.roberts@email.com", phone: "+1-555-0503" },
    { first_name: "Joseph", last_name: "Turner", email: "joseph.turner@email.com", phone: "+1-555-0504" },
    { first_name: "Cynthia", last_name: "Phillips", email: "cynthia.phillips@email.com", phone: "+1-555-0505" },
    { first_name: "Charles", last_name: "Campbell", email: "charles.campbell@email.com", phone: "+1-555-0506" },
    { first_name: "Amy", last_name: "Parker", email: "amy.parker@email.com", phone: "+1-555-0507" },
    { first_name: "Christopher", last_name: "Evans", email: "christopher.evans@email.com", phone: "+1-555-0508" }
  ]

  qualified_leads.each do |customer_data|
    customer = Customer.find_or_create_by!(email: customer_data[:email]) do |c|
      c.agency = test_agency
      c.first_name = customer_data[:first_name]
      c.last_name = customer_data[:last_name]
      c.phone = customer_data[:phone]
      c.active = true
      c.password = "password123"
      c.password_confirmation = "password123"
      c.created_at = rand(1..60).days.ago
    end

    # Create 1-2 bookings (recent activity)
    num_bookings = rand(1..2)
    num_bookings.times do |i|
      booking_date = rand(1..60).days.ago

      Booking.find_or_create_by!(
        customer: customer,
        scheduled_date: booking_date
      ) do |b|
        b.agency = test_agency
        b.service = created_services.sample
        b.cleaner = created_cleaners.sample
        b.status = "completed"
        b.total_price = rand(100..250)
        b.frequency_of_service = "one-time"
        b.type_of_service = "regular"
        b.total_sq_ft = rand(1000..3000).to_s
        b.total_bedrooms = rand(2..5).to_s
        b.total_bathrooms = rand(2..4).to_s
        b.dirt_code = "medium"
      end
    end
  end

  # Create test agency admin
  puts "\n👤 Creating test agency admin..."
  AgencyAdmin.find_or_create_by!(email: test_agency.owner_email) do |admin|
    admin.agency = test_agency
    admin.name = "Test Owner"
    admin.role = "owner"
    admin.status = "active"
    admin.password = "password123"
    admin.password_confirmation = "password123"
  end

  puts "Test agency admin created"

  # Create teams
  puts "\n👥 Creating teams..."
  team_names = [ "Blue Team", "Red Team", "Green Team", "Morning Crew", "Evening Crew" ]

  rand(1..3).times do |i|
    team_name = team_names.sample
    team = Team.find_or_create_by!(name: team_name, agency: test_agency)

    # Add 1-3 random cleaners to the team
    team_cleaners = created_cleaners.sample(rand(1..[ 3, created_cleaners.length ].min))
    team_cleaners.each do |cleaner|
      TeamMember.find_or_create_by!(team: team, cleaner: cleaner)
    end
  end

  puts "Teams created"

  # Summary
  total_customers = Customer.count
  total_bookings = Booking.count
  recurring_count = Customer.recurring_customers(test_agency)
  first_time_count = Customer.first_time_clients(test_agency)
  churned_count = Customer.churned_customers(test_agency)
  qualified_count = Customer.qualified_leads(test_agency)

  puts "\n Seeding completed successfully!"
  puts "\n Customer Insights Summary:"
  puts "   • Total Customers: #{total_customers}"
  puts "   • Total Bookings: #{total_bookings}"
  puts "   • Recurring Customers: #{recurring_count}"
  puts "   • First-time Clients: #{first_time_count}"
  puts "   • Churned Customers: #{churned_count}"
  puts "   • Qualified Leads: #{qualified_count}"
  puts "\n Chart Data:"
  puts "   • Recurring: #{recurring_count} (#{((recurring_count.to_f / total_customers) * 100).round(1)}%)"
  puts "   • New: #{first_time_count} (#{((first_time_count.to_f / total_customers) * 100).round(1)}%)"
  puts "   • Churned: #{churned_count} (#{((churned_count.to_f / total_customers) * 100).round(1)}%)"
  puts "\n Access your dashboard at: http://test.localhost:3000/agency/dashboard"
  puts " Login: test@mail.com / password123"
end

puts "\nCleanBooking App seeding completed!"
