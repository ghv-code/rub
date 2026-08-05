TESTS_FOLDER = tests
TESTS_FILES = $(wildcard $(TESTS_FOLDER)/*.sh)

.PHONY: tests $(TESTS_FILES)

test: tests
tests: $(TESTS_FILES)

$(TESTS_FOLDER)/*.sh:
	@shtk build -m shtk_unittest_main $@
	@echo "\tRunning:" $(basename $@)
	@./$(basename $@)

install:
	@./rub install

uninstall:
	@./rub uninstall

clean:
	rm $(filter-out %.sh,$(wildcard $(TESTS_FOLDER)/*))
