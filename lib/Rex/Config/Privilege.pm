package Rex::Config::Privilege;
use v5.14.4;
use strict;
use warnings;

our $VERSION = '9999.99.99_99'; # VERSION

use Rex::Privilege;

my %_config;

sub become {
  my ( $class, $value ) = @_;
  return $_config{become} if @_ <= 1;
  return $_config{become} = $value;
}

sub become_method {
  my ( $class, $value ) = @_;
  return $_config{become_method} if @_ <= 1;

  if ( defined $value ) {
    my %known = map { $_ => 1 } Rex::Privilege->known_methods;
    die "Unknown privilege method '$value'\n" if !$known{$value};
  }

  return $_config{become_method} = $value;
}

sub become_user {
  my ( $class, $value ) = @_;
  return $_config{become_user} // 'root' if @_ <= 1;
  return $_config{become_user} = $value;
}

sub become_password {
  my ( $class, $value ) = @_;
  return $_config{become_password} if @_ <= 1;
  return $_config{become_password} = $value;
}

1;
