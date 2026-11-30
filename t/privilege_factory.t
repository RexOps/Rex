use strict;
use warnings;
use Test::More;

use Rex::Privilege;

subtest 'known_methods' => sub {
    is_deeply(
        [ Rex::Privilege->known_methods ],
        ['doas'],
        'only doas is registered',
    );

    done_testing;
};

subtest 'happy path' => sub {
    my $doas = Rex::Privilege->create('doas');
    isa_ok($doas, 'Rex::Privilege::Doas', 'create(doas) returns a Doas');
    isa_ok($doas, 'Rex::Privilege::Base', 'Doas inherits from Base');
    is($doas->method, 'doas', 'plugin reports its method name');
    is($doas->user, 'root', 'default user is root');

    done_testing;
};

subtest 'options pass through to the plugin' => sub {
    my $foo = Rex::Privilege->create('doas', user => 'foo');
    is($foo->user, 'foo', 'user forwarded to plugin');

    # TODO: Remove this, only for testing
    my $withpw = eval { Rex::Privilege->create('doas', password => 'secret') };
    ok($withpw, 'factory does not reject doas + password')
        or diag("factory should pass args through unchanged: $@");

    done_testing;
};

subtest 'missing or empty method' => sub {
    eval { Rex::Privilege->create(undef) };
    like($@, qr/privilege requires a method/, 'undef method rejected');

    eval { Rex::Privilege->create('') };
    like($@, qr/privilege requires a method/, 'empty method rejected');

    done_testing;
};

subtest 'unknown methods' => sub {
    eval { Rex::Privilege->create('sudo') };
    like(
        $@,
        qr/Unknown privilege escalation method 'sudo'/,
        'sudo not yet a plugin',
    );

    done_testing;
};

subtest 'fresh instances' => sub {
    # Two consecutive creates must produce independent objects
    my $a = Rex::Privilege->create('doas', user => 'foobar');
    my $b = Rex::Privilege->create('doas');
    is($a->user, 'foobar', 'first instance keeps foobar');
    is($b->user, 'root',  'second instance has default root');
    isnt($a, $b, 'factory returns fresh instances');

    done_testing;
};

done_testing;
