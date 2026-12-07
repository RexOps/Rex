package Rex::Privilege::Doas;
use v5.14.4;
use strict;
use warnings;

our $VERSION = '9999.99.99_99'; # VERSION

use parent 'Rex::Privilege::Base';

sub method {
  return 'doas';
}

sub wrap {
  my ( $self, $command ) = @_;
  my @args = ( 'doas', '-n' );
  if ( $self->user ne 'root' ) {
    push @args, '-u', $self->user;
  }
  return join( ' ', @args, $command );
}

1;
