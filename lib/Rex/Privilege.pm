package Rex::Privilege;
use strict;
use warnings;

my %PLUGINS = (
    doas => 'Rex::Privilege::Doas',
);

sub known_methods { sort keys %PLUGINS }

sub create {
    my ($class, $method, %args) = @_;

    die "privilege requires a method\n"
        unless defined $method && length $method;

    my $impl = $PLUGINS{$method}
        or die "Unknown privilege escalation method '$method'\n";

    (my $file = $impl) =~ s{::}{/}g;
    require "$file.pm";

    return $impl->new(%args);
}

1;
