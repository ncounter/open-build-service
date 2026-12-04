# Exercises DBI/DBD::SQLite through the real BSSQLite wrapper (temp database).
use strict;
use warnings;

use Test::More tests => 8;
use FindBin;
use File::Temp qw(tempdir);

use lib "$FindBin::Bin/lib/";
use Test::Mock::BSConfig;

require_ok('BSSQLite');

my $dir = tempdir(CLEANUP => 1);
my $h = BSSQLite::connectdb("$dir/test.db");
ok($h, 'connectdb opens a SQLite database');

BSSQLite::dbdo($h, 'CREATE TABLE packages (name TEXT PRIMARY KEY, size INTEGER)');
BSSQLite::begin_work($h);
BSSQLite::dbdo($h, "INSERT INTO packages (name, size) VALUES ('foo', 1)");
BSSQLite::dbdo($h, "INSERT INTO packages (name, size) VALUES ('bar', 2)");
BSSQLite::commit($h);

is_deeply([BSSQLite::list_tables($h)], ['packages'], 'list_tables');
is_deeply([BSSQLite::list_columns($h, 'packages')], ['name', 'size'], 'list_columns');
is_deeply([BSSQLite::selectrow($h, 'SELECT name, size FROM packages WHERE name = ?', 'foo')], ['foo', 1], 'selectrow with bind value');
is_deeply([sort(BSSQLite::selectcol($h, 'SELECT name FROM packages'))], ['bar', 'foo'], 'selectcol');

BSSQLite::foreignkeys($h, 1);
BSSQLite::synchronous($h, 0);
is(scalar(BSSQLite::selectrow($h, 'PRAGMA foreign_keys')), 1, 'foreign_keys pragma applied');

$h->disconnect;
ok(-s "$dir/test.db", 'database file was written');
