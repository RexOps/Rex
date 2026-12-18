package main;

use v5.14.4;
use strict;
use warnings;

our $VERSION = '9999.99.99_99';

use Test::More;
use Test::Fatal;

use Rex::Privilege;

use constant METHOD_DOAS  => 'doas';
use constant DEFAULT_USER => 'root';

my $msg_requires_method = "privilege requires a method\n";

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
  is( $doas->method_name, METHOD_DOAS,  'plugin reports its method name' );
  is( $doas->user,        DEFAULT_USER, 'default user is root' );

  done_testing;
};

subtest 'options pass through to the plugin' => sub {
  my $user_foo = 'foo';
  my $foo      = Rex::Privilege->create( METHOD_DOAS, user => $user_foo );
  is( $foo->user, $user_foo, 'user forwarded to plugin' );

  done_testing;
};

subtest 'missing or empty method' => sub {

  is( exception { Rex::Privilege->create(undef) },
    $msg_requires_method, 'undef method rejected' );

  is( exception { Rex::Privilege->create(q{}) },
    $msg_requires_method, 'empty method rejected' );

  done_testing;
};

subtest 'unknown methods' => sub {
  is(
    exception { Rex::Privilege->create('password') },
    "Unknown privilege method 'password'\n",
    'unknown method rejected'
  );

  done_testing;
};

subtest 'fresh instances' => sub {
  my $user_foobar = 'foobar';
  my $foobar      = Rex::Privilege->create( METHOD_DOAS, user => $user_foobar );
  my $root        = Rex::Privilege->create(METHOD_DOAS);
  is( $foobar->user, $user_foobar, 'first instance keeps foobar' );
  is( $root->user,   DEFAULT_USER, 'second instance has default root' );
  isnt( $foobar, $root, 'factory returns fresh instances' );

  done_testing;
};

subtest 'validate config options' => sub {
  my $user_puffy = 'puffy';
  is(
    exception {
      Rex::Privilege->validate_options(
        method => METHOD_DOAS,
        usr    => $user_puffy
      );
    },
    "Unknown setting 'usr'\n",
    'unknown key rejected',
  );

  my $settings = { method => METHOD_DOAS, user => $user_puffy };

  is_deeply(
    { Rex::Privilege->validate_options( %{$settings} ) },
    $settings, 'key accepted and returned the same settings',
  );

  done_testing;
};

done_testing;

1;
