package Rex::Privilege;
use v5.14.4;
use strict;
use warnings;

our $VERSION = '9999.99.99_99'; # VERSION

use Module::Load qw(load);

# Registry of privilege escalation methods
my %PLUGINS = ( doas => 'Rex::Privilege::Doas', );

sub known_methods {
  return ( sort keys %PLUGINS );

}

sub create {
  my ( $class, $method, %args ) = @_;

  if ( !defined $method || !length $method ) {
    die "privilege requires a method\n";
  }

  my $impl = $PLUGINS{$method};
  if ( !$impl ) {
    die "Unknown privilege escalation method '$method'\n";
  }

  load($impl);

  return $impl->new(%args);
}

1;
