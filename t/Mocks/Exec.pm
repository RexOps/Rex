package Mocks::Exec;
use v5.14.4;
use strict;
use warnings;

our $VERSION = '9999.99.99_99';

sub new {
  return bless {}, shift;
}

## no critic (Subroutines::ProhibitBuiltinHomonyms)
sub exec {
  my ( $self, $cmd ) = @_;
  $self->{last_cmd} = $cmd;
  return q{};
}

sub get_last_cmd {
  my ($self) = @_;
  return $self->{last_cmd};
}

1;
