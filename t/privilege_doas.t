use strict;
use warnings;

our $VERSION = '9999.99.99_99';

use Test::More;

use Rex::Privilege::Doas;

isa_ok( Rex::Privilege::Doas->new, 'Rex::Privilege::Doas' );
isa_ok( Rex::Privilege::Doas->new, 'Rex::Privilege::Base' );

is( Rex::Privilege::Doas->new->method, 'doas', 'method name' );

is( Rex::Privilege::Doas->new->wrap('id'),
  'doas -n id', 'root: doas -n <cmd>' );

is(
  Rex::Privilege::Doas->new( user => 'foobar' )->wrap('id'),
  'doas -n -u foobar id',
  'explicit user: -u <user> before <cmd>'
);

is(
  Rex::Privilege::Doas->new( user => 'root' )->wrap('id'),
  'doas -n id',
  'explicit root: no -u root emitted'
);

is(
  Rex::Privilege::Doas->new->wrap('cat /etc/hosts'),
  'doas -n cat /etc/hosts',
  'multi-word command preserved'
);

is(
  Rex::Privilege::Doas->new( user => 'foobar' )->wrap('sh -c "exit 0"'),
  'doas -n -u foobar sh -c "exit 0"',
  'argument order: -n -u USER CMD (quotes preserved)'
);

unlike( Rex::Privilege::Doas->new->wrap('id'),
  qr/\s\z/, 'no trailing whitespace' );

unlike( Rex::Privilege::Doas->new->wrap('id'), qr/\s{2}/, 'no double spaces' );

my $d = Rex::Privilege::Doas->new( user => 'foobar' );
is( $d->wrap('id'), 'doas -n -u foobar id', 'first call' );
is( $d->wrap('id'), 'doas -n -u foobar id', 'second call, no state leak' );

done_testing;
