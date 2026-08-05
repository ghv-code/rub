shtk_import unittest

VERSION=0.1.1
APP_NAME=rub
AUTHOR=ghv
INSTALL_PATH=/usr/bin/$APP_NAME
CONFIG_NAME=.rul
FALLBACK_SEP=:
__RUB_LOADED_BEFORE=1
. ./rub

shtk_unittest_add_fixture sep
sep_fixture() {
    setup() {
        # Defaults
        QUIET=true
    }

    shtk_unittest_add_test sep_fallbacks_to_col
    sep_fallbacks_to_col_test() {
        echo 'preassert'
        assert_command -s exit:0 -o inline:":" set_sep_with_fallback
        echo 'postassert'
    }

    shtk_unittest_add_test sep_sets_to_arg_single_char
    sep_sets_to_arg_single_char_test() {
        assert_command -s exit:0 -o inline:";" set_sep_with_fallback ";"
    }

    shtk_unittest_add_test sep_sets_to_arg_multi_char
    sep_sets_to_arg_multi_char_test() {
        assert_command -s exit:0 -o inline:":::" set_sep_with_fallback ":::"
    }

    shtk_unittest_add_test sep_non_quiet
    sep_non_quiet_test() {
        QUIET=false
        assert_command -s exit:0 -o inline:":" -e match:"Unspecified" set_sep_with_fallback
    }
}
