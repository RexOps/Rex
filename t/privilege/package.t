#!/usr/bin/env perl

use v5.14.4;
use warnings;

our $VERSION = '9999.99.99_99'; # VERSION

use Test::More tests => 10;
use Test::Warnings;
use Test::MockModule 0.13;

use lib 't', '../t';
use Mocks::Exec;

use Rex::Pkg::Test;
use Rex::Commands::Pkg;

use Rex::Pkg::OpenBSD;

use constant NOT_FOUND => -1;
use constant START     => 0;

my $method_doas   = 'doas';
my $method_doas_n = 'doas -n';
my $pkg_test      = 'pkg_test';
my $pkg_test_ver  = '3.8.0';

my $mock     = Mocks::Exec->new;
my $provider = Rex::Pkg::OpenBSD->new;

my $pkg       = Rex::Pkg::Test->new;
my $exec_mock = Test::MockModule->new('Rex::Interface::Exec');
$exec_mock->redefine( 'create', sub { return $mock } );

sub capture_pkg_call {
  my ( $ensure, %opt ) = @_;
  my @captured;

  my $pkg_mock = Test::MockModule->new('Rex::Pkg');
  $pkg_mock->redefine( 'get', sub { return $provider } );

  my $cmd_mock = Test::MockModule->new('Rex::Commands::Pkg');
  $cmd_mock->redefine( 'remove',  sub { push @captured, [@_] } );
  $cmd_mock->redefine( 'install', sub { push @captured, [@_] } );

  pkg $pkg_test, ensure => $ensure, %opt;

  return @captured;

}

subtest 'cmd is NOT wrapped with privilege' => sub {
  $provider->update( $pkg_test, {} );

  ok(
    index( $mock->get_last_cmd, $method_doas ) == NOT_FOUND,
    'no doas prefix',
  );

  is( $mock->get_last_cmd, '/usr/sbin/pkg_add pkg_test', 'pkg_add command', );

  done_testing;
};

subtest 'global triggers wraps in remove, with NO privilege option' => sub {
  Rex::Config->become(1);
  Rex::Config->become_method($method_doas);

  $provider->remove( $pkg_test, {} );

  my $cmd = $mock->get_last_cmd;

  ok( index( $cmd, $method_doas_n ) == START, 'remove wrapped with doas' );
  is(
    $mock->get_last_cmd,
    "doas -n /usr/sbin/pkg_delete $pkg_test",
    'remove wrapped from global config',
  );

  Rex::Config->become(0);
  Rex::Config->become_method(undef);

  done_testing;
};

subtest 'cmd is wrapped with privilege' => sub {
  $provider->update( $pkg_test, { privilege => $method_doas } );

  is(
    $mock->get_last_cmd,
    "doas -n /usr/sbin/pkg_add $pkg_test",
    'update wrapped with doas -n',
  );

  done_testing;
};

subtest 'install with privilege' => sub {
  $provider->install( $pkg_test, { privilege => $method_doas } );

  is(
    $mock->get_last_cmd,
    "doas -n /usr/sbin/pkg_add $pkg_test",
    'install wrapped with doas -n',
  );

  done_testing;
};

subtest 'remove with privilege' => sub {
  $provider->remove( $pkg_test, { privilege => $method_doas } );

  is(
    $mock->get_last_cmd,
    "doas -n /usr/sbin/pkg_delete $pkg_test",
    'remove wrapped',
  );
  done_testing;
};

subtest 'purge with privilege' => sub {
  $provider->purge( $pkg_test, { privilege => $method_doas } );

  is(
    $mock->get_last_cmd,
    "doas -n /usr/sbin/pkg_delete $pkg_test",
    'purge wrapped'
  );
  done_testing;
};

subtest 'update_system with privilege' => sub {
  $provider->update_system( privilege => $method_doas );

  ok(
    index( $mock->get_last_cmd, $method_doas_n ) == START,
    'update_system wrapped',
  );

  done_testing;
};

subtest 'pkg ensure => absent with privilege' => sub {
  my @calls = capture_pkg_call( 'absent', privilege => $method_doas );

  is( scalar @calls, 1, 'remove called exactly once' );

  my ( $type, $package, $opt ) = @{ $calls[0] };
  is( $type,             'package',    'first arg is package' );
  is( $package,          $pkg_test,    'package in remove' );
  is( $opt->{privilege}, $method_doas, 'privilege in remove' );

  done_testing;
};

subtest 'pkg ensure => version with privilege' => sub {
  my @calls = capture_pkg_call( $pkg_test_ver, privilege => $method_doas );

  is( scalar @calls, 1, 'install called exactly once' );

  my ( $type, $package, $opt ) = @{ $calls[0] || [] };
  is( $opt->{privilege}, $method_doas,  'privilege in install' );
  is( $opt->{version},   $pkg_test_ver, 'version in install' );

  done_testing;
};

done_testing;

1;
