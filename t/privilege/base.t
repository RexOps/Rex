package main;

use v5.14.4;
use strict;
use warnings;

our $VERSION = '9999.99.99_99';

use Test::More;
use Test::Fatal;

use Rex::Privilege::Base;

my $base = Rex::Privilege::Base->new;
isa_ok $base, 'Rex::Privilege::Base';

is $base->user, 'root', 'default user is root';
ok !defined $base->password, 'password undefined by default';
ok $base->is_passwordless,   'passwordless by default';

my $withpw = Rex::Privilege::Base->new( password => 'secret' );
ok defined $withpw->password, 'password stored';
ok !$withpw->is_passwordless, 'not passwordless when password set';

my $user_foobar = 'foobar';
my $foobar_obj  = Rex::Privilege::Base->new( user => $user_foobar );
is $foobar_obj->user, $user_foobar, 'user overridden via constructor';

for my $method (qw(method_name wrap)) {
  is(
    exception { $base->$method },
    "$method() must be implemented by subclass\n",
    "$method is abstract on the base",
  );
}

done_testing;

1;
