#!/usr/bin/env perl
use strict;
use warnings;
use Test::More;
use Module::CoreList;
use Path::Tiny qw( path );

# Every module loaded by lib/ and bin/ must be declared in the cpanfile.
# Core modules and the distribution's own namespace need no declaration.

my $root = path(__FILE__)->parent->parent;

my %declared = map { $_ => 1 }
    $root->child('cpanfile')->slurp_utf8 =~ /^\s*requires\s+'([^']+)'/mg;

my %used;
my @files;
my $iter = $root->child('lib')->iterator({ recurse => 1 });
while (my $f = $iter->()) {
    push @files, $f if $f->is_file && $f->basename =~ /\.pm\z/;
}
push @files, $root->child('bin')->children;

for my $file (@files) {
    for my $line ($file->lines_utf8) {
        next unless $line =~ /^\s*(?:use|require)\s+([A-Za-z_][\w:]*)/;
        $used{$1} = 1;
    }
}

for my $module (sort keys %used) {
    next if $module =~ /\A(?:strict|warnings|utf8|feature|lib|parent|base|vars|constant)\z/;
    next if $module =~ /\AWWW::ARDB(?:::|\z)/;
    next if defined Module::CoreList->first_release($module);
    ok($declared{$module}, $module . ' is declared in the cpanfile');
}

ok(scalar(keys %used) > 5, 'found use statements in lib/ and bin/');

# MooX::Cmd 1.002, which the CLI is built on, requires perl 5.012: the cpanfile
# has to declare that floor and that MooX::Cmd, so an older perl reports NA.
my ($perl) = $root->child('cpanfile')->slurp_utf8
    =~ /^\s*requires\s+'perl',\s*'([^']+)'/m;
ok(defined $perl, 'cpanfile declares the minimum perl');
cmp_ok(defined $perl ? $perl : 0, '>=', 5.012,
    'minimum perl is at least 5.012, as MooX::Cmd 1.002 requires it');
my ($moox_cmd) = $root->child('cpanfile')->slurp_utf8
    =~ /^\s*requires\s+'MooX::Cmd',\s*'([^']+)'/m;
cmp_ok(defined $moox_cmd ? $moox_cmd : 0, '>=', 1.002,
    'cpanfile asks for MooX::Cmd 1.002');

# The tests run subtests without a plan of their own; the implicit
# done_testing() there arrived in Test::More 0.96. perl 5.12 ships 0.94,
# so the version is declared.
my ($test_more) = $root->child('cpanfile')->slurp_utf8
    =~ /^\s*requires\s+'Test::More',\s*'([^']+)'/m;
cmp_ok(defined $test_more ? $test_more : 0, '>=', 0.96,
    'cpanfile asks for Test::More 0.96, the first with subtests without a plan');

done_testing;
