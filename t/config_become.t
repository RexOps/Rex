package main;

use strict;
use warnings;
use v5.14.4;

our $VERSION = '9999.99.99_99';

use Test::More;
use Test::Fatal;

use Rex::Config;

my $method            = 'doas';
my $user              = 'foobar';
my $password          = 'secret';
my $msg_method_stored = 'method stored';

subtest 'defaults' => sub {
  Rex::Config->become(undef);
  Rex::Config->become_method(undef);
  Rex::Config->become_user(undef);
  Rex::Config->become_password(undef);

  ok( !Rex::Config->become, 'become off by default' );
  is( Rex::Config->become_method,   undef,  'no default method' );
  is( Rex::Config->become_user,     'root', 'default user is root' );
  is( Rex::Config->become_password, undef,  'no default password' );

  done_testing;
};

subtest 'setters round-trip' => sub {
  Rex::Config->become(1);
  Rex::Config->become_method($method);
  Rex::Config->become_user($user);
  Rex::Config->become_password($password);

  ok( Rex::Config->become, 'become set' );
  is( Rex::Config->become_method,   $method,   $msg_method_stored );
  is( Rex::Config->become_user,     $user,     'user stored' );
  is( Rex::Config->become_password, $password, 'password stored' );

  done_testing;
};

subtest 'become_method does not accept unknown methods' => sub {
  is(
    exception { Rex::Config->become_method('xyz') },
    "Unknown privilege method 'xyz'\n",
    'unknown method rejected',
  );

  is(
    exception { Rex::Config->become_method('sudo') },
    "Unknown privilege method 'sudo'\n",
    'sudo is still in legacy code (lock-in)',
  );

  done_testing;
};

subtest 'become_method accepts known methods' => sub {
  is(
    exception { Rex::Config->become_method($method) },
    undef, 'doas accepted',
  );

  is( Rex::Config->become_method, $method, $msg_method_stored );

  done_testing;
};

done_testing;

1;
