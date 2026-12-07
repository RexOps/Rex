use strict;
use warnings;

our $VERSION = '9999.99.99_99';

use Test::More;
use Test::Fatal;

use Rex::Privilege::Base;

my $b = Rex::Privilege::Base->new;
isa_ok $b, 'Rex::Privilege::Base';

is $b->user, 'root', 'default user is root';
ok !defined $b->password, 'password undefined by default';
ok $b->is_passwordless,   'passwordless by default';

my $withpw = Rex::Privilege::Base->new( password => 'secret' );
ok defined $withpw->password, 'password stored';
ok !$withpw->is_passwordless, 'not passwordless when password set';

my $foobar = Rex::Privilege::Base->new( user => 'foobar' );
is $foobar->user, 'foobar', 'user overridden via constructor';

for my $m (qw(method_name wrap)) {
  is(
    exception { $b->$m },
    "$m() must be implemented by subclass\n",
    "$m is abstract on the base",
  );
}

done_testing;
