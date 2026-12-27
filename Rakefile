require "bundler/gem_tasks"
require "rake/testtask"

# Enabling the ActiveModel validation patches Micro::Case for the whole process,
# so the suite runs twice: once without it and once with it.
ACTIVEMODEL_TEST_FILES = FileList["test/micro/case/with_activemodel_validation/**/*_test.rb"]

{
  "test:base" => ["false", FileList["test/**/*_test.rb"] - ACTIVEMODEL_TEST_FILES],
  "test:activemodel_validation" => ["true", FileList["test/**/*_test.rb"]]
}.each do |name, (enable_activemodel, test_files)|
  task "#{name}:env" do
    ENV["ENABLE_ACTIVEMODEL_VALIDATION"] = enable_activemodel
  end

  Rake::TestTask.new(name => "#{name}:env") do |t|
    t.libs << "test"
    t.libs << "lib"
    t.test_files = test_files
  end
end

desc "Run the test suite without and with the ActiveModel validation"
task test: "test:base" do
  if Gem::Specification.find_all_by_name("activemodel").any?
    Rake::Task["test:activemodel_validation"].invoke
  elsif ENV["CI"]
    abort "activemodel is not in the bundle, so its tests can't run."
  else
    warn "Skipping test:activemodel_validation: activemodel is not in the bundle. " \
      "Use `bundle exec appraisal <name> rake test`."
  end
end

require "appraisal/task"

Appraisal::Task.new

desc "Run the full test suite in all supported Rails versions (both transitions modes)"
task :matrix do
  appraisals =
    if RUBY_VERSION < "3.1"
      ["rails-6-0", "rails-6-1"]
    elsif RUBY_VERSION < "3.2"
      ["rails-7-0", "rails-7-1", "rails-7-2"]
    elsif RUBY_VERSION < "3.3"
      ["rails-7-0", "rails-7-1", "rails-7-2", "rails-8-0"]
    elsif RUBY_VERSION < "3.4"
      ["rails-7-0", "rails-7-1", "rails-7-2", "rails-8-0", "rails-8-1", "rails-edge"]
    elsif RUBY_VERSION < "4.0"
      ["rails-7-2", "rails-8-0", "rails-8-1", "rails-edge"]
    else
      ["rails-8-1", "rails-edge"]
    end

  appraisals.each do |appraisal|
    ["true", "false"].each do |transitions|
      sh({"ENABLE_TRANSITIONS" => transitions}, "bundle exec appraisal #{appraisal} rake test")
    end
  end
end

task default: :test
