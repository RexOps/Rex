use strict;
use warnings;

our $VERSION = '9999.99.99_99';

use Test::More;

use Rex::Privilege;

use constant METHOD_DOAS  => 'doas';
use constant DEFAULT_USER => 'root';

subtest 'known_methods' => sub {
  is_deeply(
    [ Rex::Privilege->known_methods ],
    [METHOD_DOAS], 'only doas is registered',
  );

  done_testing;
};

subtest 'happy path' => sub {
  my $doas = Rex::Privilege->create(METHOD_DOAS);
  isa_ok( $doas, 'Rex::Privilege::Doas', 'create(doas) returns a Doas' );
  isa_ok( $doas, 'Rex::Privilege::Base', 'Doas inherits from Base' );
  is( $doas->method, METHOD_DOAS,  'plugin reports its method name' );
  is( $doas->user,   DEFAULT_USER, 'default user is root' );

  done_testing;
};

subtest 'options pass through to the plugin' => sub {
  my $foo = Rex::Privilege->create( METHOD_DOAS, user => 'foo' );
  is( $foo->user, 'foo', 'user forwarded to plugin' );

  # TODO: Remove this, only for testing
  my $withpw =
    eval { Rex::Privilege->create( METHOD_DOAS, password => 'secret' ) };
  ok( $withpw, 'factory does not reject doas + password' )
    or diag("factory should pass args through unchanged: $@");

  done_testing;
};

subtest 'missing or empty method' => sub {
  eval { Rex::Privilege->create(undef) };
  is( $@, "privilege requires a method\n", 'undef method rejected' );

  eval { Rex::Privilege->create('') };
  is( $@, "privilege requires a method\n", 'empty method rejected' );

  done_testing;
};

subtest 'unknown methods' => sub {
  eval { Rex::Privilege->create('sudo') };
  is(
    $@,
    "Unknown privilege escalation method 'sudo'\n",
    'sudo not yet a plugin',
  );

  done_testing;
};

subtest 'fresh instances' => sub {

  # Two consecutive creates must produce independent objects
  my $a = Rex::Privilege->create( METHOD_DOAS, user => 'foobar' );
  my $b = Rex::Privilege->create(METHOD_DOAS);
  is( $a->user, 'foobar',     'first instance keeps foobar' );
  is( $b->user, DEFAULT_USER, 'second instance has default root' );
  isnt( $a, $b, 'factory returns fresh instances' );

  done_testing;
};

done_testing;
