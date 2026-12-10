package Rex::Privilege;
use v5.14.4;
use strict;
use warnings;

our $VERSION = '9999.99.99_99'; # VERSION

use Module::Load qw(load);

# List of allowed escalation methods (doas, sudo, su,...)
my %PLUGINS = ( doas => 'Rex::Privilege::Doas', );

my %OPTION_SPEC = (
  method   => { required => 1, type => 'string' },
  user     => { required => 0, type => 'string' },
  password => { required => 0, type => 'string' },
);

sub validate_options {
  my ( $class, %settings ) = @_;

  for my $key ( keys %settings ) {
    die "Unknown setting '$key'\n" unless exists $OPTION_SPEC{$key};
  }

  return %settings;
}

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
    die "Unknown privilege method '$method'\n";
  }

  load($impl);

  return $impl->new(%args);
}

1;
