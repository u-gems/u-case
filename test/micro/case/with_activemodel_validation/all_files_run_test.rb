require 'test_helper'

module Micro::Case::WithActivemodelValidation
  # These files were once wrapped in a condition that stopped being true on CI,
  # and the build stayed green without them.
  class AllFilesRunTest < Minitest::Test
    def test_the_activemodel_validation_is_enabled
      assert_includes(Micro::Case.ancestors, ::ActiveModel::Validations)
    end

    def test_every_file_in_this_directory_defines_tests
      test_classes = Minitest::Runnable.runnables.select { |runnable| runnable.runnable_methods.any? }

      files_with_tests = test_classes.map do |test_class|
        File.expand_path(Object.const_source_location(test_class.name)[0]) if test_class.name
      end

      files = Dir[File.expand_path('**/*_test.rb', __dir__)]

      assert_empty(files - files_with_tests)
    end
  end
end
