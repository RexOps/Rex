package Rex::Privilege::Base;
use v5.14.4;
use strict;
use warnings;

our $VERSION = '9999.99.99_99'; # VERSION

sub new {
  my ( $class, %args ) = @_;
  return bless { user => 'root', password => undef, %args }, $class;
}

sub user {
  my ($self) = @_;
  return $self->{user};
}

sub password {
  my ($self) = @_;
  return $self->{password};
}

sub is_passwordless {
  my ($self) = @_;
  return !defined $self->password;
}

sub method_name {
  die "method_name() must be implemented by subclass\n";
}

sub wrap {
  die "wrap() must be implemented by subclass\n";
}

1;
