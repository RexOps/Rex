package Rex::Privilege::Base;
use strict;
use warnings;

sub new {
  my ( $class, %args ) = @_;
  return bless { user => 'root', password => undef, %args }, $class;
}
sub user            { $_[0]->{user} }
sub password        { $_[0]->{password} }
sub is_passwordless { !defined $_[0]->password }

sub method { die "method() must be implemented by subclass\n" }
sub wrap   { die "wrap() must be implemented by subclass\n" }

1;
