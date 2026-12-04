# Exercises Net::SSLeay through BSSSL (context creation, certificate loading).
use strict;
use warnings;

use Test::More tests => 6;
use FindBin;
use File::Temp qw(tempdir);

use lib "$FindBin::Bin/lib/";
use Test::Mock::BSConfig;

require_ok('BSSSL');

my $ctx = BSSSL::newctx();
ok($ctx, 'newctx with default verify paths');
is(BSSSL::freectx($ctx), undef, 'freectx');

my $dir = tempdir(CLEANUP => 1);
my $key = "$dir/key.pem";
my $crt = "$dir/crt.pem";
my $out = qx(openssl req -x509 -newkey rsa:2048 -nodes -keyout $key -out $crt -days 1 -subj /CN=obs-test 2>&1);
SKIP: {
  skip("openssl command line tool unavailable: $out", 3) if $? || !-s $crt;
  my $sctx = BSSSL::newctx('keyfile' => $key, 'certfile' => $crt, 'verify_file' => $crt);
  ok($sctx, 'newctx with key, certificate and verify file');
  my $ssl = Net::SSLeay::new($sctx);
  ok($ssl, 'SSL object created from the context');
  Net::SSLeay::free($ssl);
  eval { BSSSL::newctx('keyfile' => "$dir/missing.pem") };
  like($@, qr/failed to load/, 'missing key file is reported');
  BSSSL::freectx($sctx);
}
