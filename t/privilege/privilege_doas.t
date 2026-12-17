package main;

use v5.14.4;
use strict;
use warnings;

our $VERSION = '9999.99.99_99';

use Test::More;

use Rex::Privilege::Doas;

my $cmd_id            = 'id';
my $user_foobar       = 'foobar';
my $user_root         = 'root';
my $expected_root_cmd = "doas -n $cmd_id";

isa_ok( Rex::Privilege::Doas->new, 'Rex::Privilege::Doas' );
isa_ok( Rex::Privilege::Doas->new, 'Rex::Privilege::Base' );

is( Rex::Privilege::Doas->new->method_name, 'doas', 'method name' );

is( Rex::Privilege::Doas->new->wrap($cmd_id),
  $expected_root_cmd, 'root: doas -n <cmd>' );

is(
  Rex::Privilege::Doas->new( user => $user_foobar )->wrap($cmd_id),
  "doas -n -u $user_foobar $cmd_id",
  'explicit user: -u <user> before <cmd>'
);

is( Rex::Privilege::Doas->new( user => $user_root )->wrap($cmd_id),
  $expected_root_cmd, 'explicit root: no -u root emitted' );

is(
  Rex::Privilege::Doas->new->wrap('cat /etc/hosts'),
  'doas -n cat /etc/hosts',
  'multi-word command preserved'
);

is(
  Rex::Privilege::Doas->new( user => $user_foobar )->wrap('sh -c "exit 0"'),
  "doas -n -u $user_foobar sh -c \"exit 0\"",
  'argument order: -n -u USER CMD (quotes preserved)'
);

my $d = Rex::Privilege::Doas->new( user => $user_foobar );
is( $d->wrap($cmd_id), "doas -n -u $user_foobar $cmd_id", 'first call' );
is(
  $d->wrap($cmd_id),
  "doas -n -u $user_foobar $cmd_id",
  'second call, no state leak'
);

done_testing;

1;
