package Mocks::Exec;
use v5.14.4;
use strict;
use warnings;

our $VERSION = '9999.99.99_99';

sub new {
  return bless {}, shift;
}

sub exec {
  my ( $self, $command ) = @_;
  $self->{last_command} = $command;
  return q{};
}

sub get_last_command {
  my ($self) = @_;
  return $self->{last_command};
}

1;
