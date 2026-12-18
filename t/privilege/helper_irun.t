package main;

use strict;
use warnings;
use v5.14.4;

our $VERSION = '9999.99.99_99';

use Test::More;
use Test::Fatal;
use Test::MockModule 0.13;

use Rex::Commands::Run;
use Rex::Config;

use lib 't', '../t';
use Mocks::Exec;
use Rex::Helper::Run qw(i_run);

my $mock = Mocks::Exec->new;

my $cmd_id      = 'id';
my $method_doas = 'doas';
my $user_yo_soy = 'yo-soy';

{
  my $exec_mock = Test::MockModule->new('Rex::Interface::Exec');
  $exec_mock->redefine( 'create', sub { return $mock } );

  subtest 'default: no wrapping' => sub {
    i_run $cmd_id;
    is( $mock->get_last_cmd, $cmd_id,
      'irun without privilege, it is not wrapped' );

    done_testing;
  };

  subtest 'With privilege, string form' => sub {
    i_run $cmd_id, privilege => $method_doas;
    is( $mock->get_last_cmd, "doas -n $cmd_id", 'i_run, privilege => doas' );

    done_testing;
  };

  subtest 'With privilege => hash form' => sub {
    i_run $cmd_id,
      privilege => { method => $method_doas, user => $user_yo_soy };
    is(
      $mock->get_last_cmd,
      "doas -n -u $user_yo_soy $cmd_id",
      'i_run with, privilege => { method, user }',
    );

    done_testing;
  };

  subtest 'With privilege => 1 rejected' => sub {
    is(
      exception { i_run $cmd_id, privilege => 1 },
      "privilege requires a method\n",
      'only boolean needs a method',
    );

    done_testing;
  };

  subtest 'global become via config' => sub {
    Rex::Config->become(1);
    Rex::Config->become_method($method_doas);
    i_run $cmd_id;
    is( $mock->get_last_cmd, "doas -n $cmd_id", 'global become wraps i_run' );

    Rex::Config->become(0);
    Rex::Config->become_method(undef);

    done_testing;
  };
  done_testing;
}

1;
