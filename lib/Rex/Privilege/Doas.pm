package Rex::Privilege::Doas;
use strict;
use warnings;

use parent 'Rex::Privilege::Base';

sub method { 'doas' }

sub wrap {
    my ($self, $command) = @_;
    my @args = ('doas', '-n');
    push @args, '-u', $self->user if $self->user ne 'root';
    return join(' ', @args, $command);
}

1;
