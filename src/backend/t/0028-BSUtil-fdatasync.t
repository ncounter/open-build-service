# Exercises File::Sync through BSUtil's fdatasync-before-rename path.
use strict;
use warnings;

use Test::More tests => 5;
use FindBin;
use File::Temp qw(tempdir);

use lib "$FindBin::Bin/lib/";
use Test::Mock::BSConfig;

require_ok('BSUtil');

my $dir = tempdir(CLEANUP => 1);

BSUtil::set_fdatasync_before_rename();
ok(defined(&File::Sync::fdatasync_fd), 'File::Sync::fdatasync_fd is available');

BSUtil::writestr("$dir/file.new", "$dir/file", "hello fdatasync\n");
ok(!-e "$dir/file.new", 'temporary file renamed');
is(BSUtil::readstr("$dir/file"), "hello fdatasync\n", 'content written and synced');

open(my $fh, '<', "$dir/file") || die("$dir/file: $!\n");
my $r = eval { BSUtil::do_fdatasync(fileno($fh)); 1 };
ok($r, 'do_fdatasync on an open descriptor');
close($fh);
