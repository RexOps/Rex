package main;

use strict;
use warnings;
use v5.14.4;

our $VERSION = '9999.99.99_99';

use Test::More;
use Test::Fatal;

use Rex::Commands::Run;
use Rex::Config;

my $cmd_id      = 'id';
my $method_doas = 'doas';

{

  package MockExec;
  our $last;

  sub exec {
    my ( $self, $command ) = @_;
    $last = $command;
    return '';
  }
}

my $mock = bless {}, 'MockExec';

{
  local *Rex::Interface::Exec::create = sub { return $mock };

  subtest 'default: no wrapping' => sub {
    run 'id';
    is( $MockExec::last, 'id', 'plain run is not wrapped' );

    done_testing;
  };

  subtest 'With privilege, string form' => sub {
    run 'id', privilege => 'doas';
    is( $MockExec::last, 'doas -n id', 'run with privilege => doas' );

    done_testing;
  };

  subtest 'With privilege, hash form' => sub {
    run 'id', privilege => { method => 'doas', user => 'yo-soy' };
    is(
      $MockExec::last,
      'doas -n -u yo-soy id',
      'run with privilege => { method, user }',
    );

    done_testing;
  };

  subtest 'With privilege => 1 rejected' => sub {
    is(
      exception { run 'id', privilege => 1 },
      "privilege requires a method\n",
      'only boolean needs a method',
    );

    done_testing;
  };

  subtest 'global become via config' => sub {
    Rex::Config->become(1);
    Rex::Config->become_method('doas');
    run 'id';
    is( $MockExec::last, 'doas -n id', 'global become wraps run' );

    Rex::Config->become(0);
    Rex::Config->become_method(undef);

    done_testing;
  };

}

done_testing;

1;
