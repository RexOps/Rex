package Rex::Privilege;
use v5.14.4;
use strict;
use warnings;

our $VERSION = '9999.99.99_99'; # VERSION

use Module::Load qw(load);

use constant REF_HASH => 'HASH';

# List of allowed escalation methods (doas, sudo, su,...)
my %PLUGINS = ( doas => 'Rex::Privilege::Doas', );

my $TYPE_STRING = 'string';
my %OPTION_SPEC = (
  method   => { required => 1, type => $TYPE_STRING },
  user     => { required => 0, type => $TYPE_STRING },
  password => { required => 0, type => $TYPE_STRING },
);

sub validate_options {
  my ( $class, %settings ) = @_;

  for my $key ( keys %settings ) {
    die "Unknown setting '$key'\n" if !exists $OPTION_SPEC{$key};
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

sub wrap_command {
  my ( $class, $command, $privilege_option ) = @_;

  my $privilege = $privilege_option || Rex::Config->become;
  if ( !$privilege ) {
    return $command;
  }

  my %settings =
      ref $privilege eq REF_HASH                ? %{$privilege}
    : $privilege =~ /\A [[:alpha:]_] \w* \z/smx ? ( method => $privilege )
    :                                             ();

  if (%settings) {
    Rex::Privilege->validate_options(%settings);
  }

  my $plugin = Rex::Privilege->create(
    $settings{method} // Rex::Config->become_method,
    user     => $settings{user}     // Rex::Config->become_user,
    password => $settings{password} // Rex::Config->become_password,
  );

  Rex::Logger::debug( sprintf 'wrap_command: method=%s command=%s',
    $plugin->method_name, $command );

  return $plugin->wrap($command);
}

1;
