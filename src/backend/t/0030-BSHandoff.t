# Exercises Socket::MsgHdr through BSHandoff (file descriptor passing).
use strict;
use warnings;

use Test::More tests => 5;
use FindBin;
use Socket;

use lib "$FindBin::Bin/lib/";
use Test::Mock::BSConfig;

# Socket::MsgHdr defines its accessors in INIT blocks, so it must be loaded at compile time.
BEGIN { use_ok('BSHandoff'); }

socketpair(my $a, my $b, AF_UNIX, SOCK_STREAM, PF_UNSPEC) || die("socketpair: $!\n");

my $req = "GET /status HTTP/1.0\r\n\r\n";
BSHandoff::handoffsender({'socket' => $a, 'nullhandoff' => 1}, undef, $req);

my ($buf, $fd) = BSHandoff::receivefd($b, length($req));
is($buf, $req, 'request data is handed over');
ok($fd, 'a descriptor is attached');
ok(fileno($fd) > 2, 'the descriptor was reopened in the receiver');

close($a);
eval { BSHandoff::receivefd($b, 10) };
like($@, qr/no socket attached/, 'closed peer without a descriptor is reported');
