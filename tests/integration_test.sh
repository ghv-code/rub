#!/bin/sh
shtk_import unittest

VERSION=0.1.1
APP_NAME=rub
AUTHOR=ghv
INSTALL_PATH=/usr/bin/$APP_NAME
CONFIG_NAME=.rul
FALLBACK_SEP=:
__RUB_LOADED_BEFORE=1
. ./rub

shtk_unittest_add_fixture integration
integration_fixture() {
    shtk_unittest_add_test no_rule
    no_rule_test() {
        assert_command -s exit:1 -o match:"Could not load" main
    }

    shtk_unittest_add_test single_file_backup
    single_file_backup_test() {
        # setup
        QUIET=true
        echo "cmd='echo test'" >"$CONFIG_NAME"
        # assert
        assert_command -s exit:0 -o inline:"test\n" main
    }

    shtk_unittest_add_test double_file_backup
    double_file_backup_test() {
        # setup
        QUIET=true
        echo "cmd='echo 0'" >"$CONFIG_NAME"
        echo "allow=*" >>"$CONFIG_NAME"
        mkdir a
        echo "cmd='echo 1'" >a/"$CONFIG_NAME"
        # assert
        assert_command -s exit:0 -o inline:"1\n0\n" main
    }

    shtk_unittest_add_test depth_backup
    depth_backup_test() {
        # setup
        QUIET=true
        echo "cmd='echo 0'" >"$CONFIG_NAME"
        echo "allow=*" >>"$CONFIG_NAME"
        mkdir a
        echo "cmd='echo 1'" >a/"$CONFIG_NAME"
        echo "allow=*" >>a/"$CONFIG_NAME"
        mkdir a/b
        echo "cmd='echo 2'" >a/b/"$CONFIG_NAME"
        echo "allow=*" >>a/b/"$CONFIG_NAME"
        mkdir a/b/c
        echo "cmd='echo 3'" >a/b/c/"$CONFIG_NAME"
        #assert
        assert_command -s exit:0 -o inline:"3\n2\n1\n0\n" main
    }

    shtk_unittest_add_test breadth_backup
    breadth_backup_test() {
        # setup
        QUIET=true
        echo "cmd='echo 0'" >"$CONFIG_NAME"
        echo "allow=*" >>"$CONFIG_NAME"
        mkdir a
        echo "cmd='echo 1'" >a/"$CONFIG_NAME"
        echo "allow=*" >>a/"$CONFIG_NAME"
        mkdir b
        echo "cmd='echo 2'" >b/"$CONFIG_NAME"
        echo "allow=*" >>b/"$CONFIG_NAME"
        mkdir c
        echo "cmd='echo 3'" >c/"$CONFIG_NAME"
        #assert
        assert_command -s exit:0 -o inline:"1\n2\n3\n0\n" main
    }

    shtk_unittest_add_test ignore_single_folder
    ignore_single_folder_test() {
        # setup
        QUIET=true
        echo "cmd='echo 0'" >"$CONFIG_NAME"
        echo "allow=*" >>"$CONFIG_NAME"
        echo "ignore='b'" >>"$CONFIG_NAME"
        mkdir a
        echo "cmd='echo 1'" >a/"$CONFIG_NAME"
        mkdir b
        echo "cmd='echo 2'" >b/"$CONFIG_NAME"
        mkdir c
        echo "cmd='echo 3'" >c/"$CONFIG_NAME"
        #assert
        assert_command -s exit:0 -o inline:"1\n3\n0\n" main
    }

    shtk_unittest_add_test allow_single_folder
    allow_single_folder_test() {
        # setup
        QUIET=true
        echo "cmd='echo 0'" >"$CONFIG_NAME"
        echo "allow=b" >>"$CONFIG_NAME"
        mkdir a
        echo "cmd='echo 1'" >a/"$CONFIG_NAME"
        mkdir b
        echo "cmd='echo 2'" >b/"$CONFIG_NAME"
        mkdir c
        echo "cmd='echo 3'" >c/"$CONFIG_NAME"
        #assert
        assert_command -s exit:0 -o inline:"2\n0\n" main
    }

    shtk_unittest_add_test ignore_allowed_folders
    ignore_allowed_folders_test() {
        # setup
        QUIET=true
        echo "cmd='echo 0'" >"$CONFIG_NAME"
        echo "allow=a:b" >>"$CONFIG_NAME"
        echo "ignore=b" >>"$CONFIG_NAME"
        mkdir a
        echo "cmd='echo 1'" >a/"$CONFIG_NAME"
        mkdir b
        echo "cmd='echo 2'" >b/"$CONFIG_NAME"
        mkdir c
        echo "cmd='echo 3'" >c/"$CONFIG_NAME"
        #assert
        assert_command -s exit:0 -o inline:"1\n0\n" main
    }

    shtk_unittest_add_test allow_multi_folder
    allow_multi_folder_test() {
        # setup
        QUIET=true
        echo "cmd='echo 0'" >"$CONFIG_NAME"
        echo "sep=:" >>"$CONFIG_NAME"
        echo "allow='b:c'" >>"$CONFIG_NAME"
        mkdir a
        echo "cmd='echo 1'" >a/"$CONFIG_NAME"
        mkdir b
        echo "cmd='echo 2'" >b/"$CONFIG_NAME"
        mkdir c
        echo "cmd='echo 3'" >c/"$CONFIG_NAME"
        #assert
        assert_command -s exit:0 -o inline:"2\n3\n0\n" main
    }

    shtk_unittest_add_test allow_multi_folder_multi_char_sep
    allow_multi_folder_multi_char_sep_test() {
        # setup
        QUIET=true
        echo "cmd='echo 0'" >"$CONFIG_NAME"
        echo "sep=::" >>"$CONFIG_NAME"
        echo "allow='b::c'" >>"$CONFIG_NAME"
        mkdir a
        echo "cmd='echo 1'" >a/"$CONFIG_NAME"
        mkdir b
        echo "cmd='echo 2'" >b/"$CONFIG_NAME"
        mkdir c
        echo "cmd='echo 3'" >c/"$CONFIG_NAME"
        #assert
        assert_command -s exit:0 -o inline:"2\n3\n0\n" main
    }

    shtk_unittest_add_test ordered_backup
    ordered_backup_test() {
        # setup
        QUIET=true
        echo "cmd='echo 0'" >"$CONFIG_NAME"
        echo "allow=*" >>"$CONFIG_NAME"
        echo "mode=mixed" >>"$CONFIG_NAME"
        echo "order='b::c::a'" >>"$CONFIG_NAME"
        mkdir a
        echo "cmd='echo 1'" >a/"$CONFIG_NAME"
        echo "allow=*" >>a/"$CONFIG_NAME"
        mkdir b
        echo "cmd='echo 2'" >b/"$CONFIG_NAME"
        echo "allow=*" >>b/"$CONFIG_NAME"
        mkdir c
        echo "cmd='echo 3'" >c/"$CONFIG_NAME"
        # assert
        assert_command -s exit:0 -o inline:"2\n3\n1\n0\n" main
    }

    shtk_unittest_add_test ordered_backup_different_sep_single_char
    ordered_backup_different_sep_single_char_test() {
        # setup
        QUIET=true
        echo "cmd='echo 0'" >"$CONFIG_NAME"
        echo "allow=*" >>"$CONFIG_NAME"
        echo "mode=mixed" >>"$CONFIG_NAME"
        echo "sep=-" >>"$CONFIG_NAME"
        echo "order='b--c--a'" >>"$CONFIG_NAME"
        mkdir a
        echo "cmd='echo 1'" >a/"$CONFIG_NAME"
        echo "allow=*" >>a/"$CONFIG_NAME"
        mkdir b
        echo "cmd='echo 2'" >b/"$CONFIG_NAME"
        echo "allow=*" >>b/"$CONFIG_NAME"
        mkdir c
        echo "cmd='echo 3'" >c/"$CONFIG_NAME"
        # assert
        assert_command -s exit:0 -o inline:"2\n3\n1\n0\n" main
    }

    shtk_unittest_add_test ordered_backup_different_sep_multi_char
    ordered_backup_different_sep_multi_char_test() {
        # setup
        QUIET=true
        echo "cmd='echo 0'" >"$CONFIG_NAME"
        echo "allow=*" >>"$CONFIG_NAME"
        echo "mode=mixed" >>"$CONFIG_NAME"
        echo "sep=--" >>"$CONFIG_NAME"
        echo "order='b----c----a'" >>"$CONFIG_NAME"
        mkdir a
        echo "cmd='echo 1'" >a/"$CONFIG_NAME"
        echo "allow=*" >>a/"$CONFIG_NAME"
        mkdir b
        echo "cmd='echo 2'" >b/"$CONFIG_NAME"
        echo "allow=*" >>b/"$CONFIG_NAME"
        mkdir c
        echo "cmd='echo 3'" >c/"$CONFIG_NAME"
        # assert
        assert_command -s exit:0 -o inline:"2\n3\n1\n0\n" main
    }

    shtk_unittest_add_test sync_backup
    sync_backup_test() {
        # setup
        QUIET=true
        echo "cmd='echo 0'" >"$CONFIG_NAME"
        echo "allow=*" >>"$CONFIG_NAME"
        echo "mode=sync" >>"$CONFIG_NAME"
        mkdir a
        echo "cmd='sleep 3; echo 1'" >a/"$CONFIG_NAME"
        echo "allow=*" >>a/"$CONFIG_NAME"
        mkdir b
        echo "cmd='sleep 2; echo 2'" >b/"$CONFIG_NAME"
        echo "allow=*" >>b/"$CONFIG_NAME"
        mkdir c
        echo "cmd='sleep 1; echo 3'" >c/"$CONFIG_NAME"
        # assert
        assert_command -s exit:0 -o inline:"1\n2\n3\n0\n" main
    }

    shtk_unittest_add_test async_backup
    async_backup_test() {
        # setup
        QUIET=true
        echo "cmd='echo 0'" >"$CONFIG_NAME"
        echo "allow=*" >>"$CONFIG_NAME"
        echo "mode=async" >>"$CONFIG_NAME"
        mkdir a
        echo "cmd='sleep 3; echo 1'" >a/"$CONFIG_NAME"
        echo "allow=*" >>a/"$CONFIG_NAME"
        mkdir b
        echo "cmd='sleep 2; echo 2'" >b/"$CONFIG_NAME"
        echo "allow=*" >>b/"$CONFIG_NAME"
        mkdir c
        echo "cmd='sleep 1; echo 3'" >c/"$CONFIG_NAME"
        # assert
        assert_command -s exit:0 -o inline:"3\n2\n1\n0\n" main
    }
}
