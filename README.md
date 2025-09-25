# CleanBooking
CleanBooking is a Ruby on Rails app deployed using Heroku with a PSQL Addon

### Local Development

1. Run `./bin/bundle install.
2 Create an `.env` file.
3. To run the app run `bin/dev`.

##### Environment Variables

```
STRIPE_PUBLISHABLE_KEY='pk_...'
STRIPE_SECRET_KEY='sk_...'
STRIPE_WEBHOOK_SECRET='whsec_...'
DATABASE_URL='postgres://<username>:<password>@<host>:<port>/<database>' | 'postgres://postgres:postgres@localhost:5432/cleanbooking'
```

##### New Gems
If you are adding a new gem, please write it in this format:

```
# Short Gem Info If Needed [link to documentation, github repo]
gem "gem_name", :version , :attributes
```

This will help future developers with maintenance.