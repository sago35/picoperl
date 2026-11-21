# our も use strict も無いパッケージの素のグローバルは、そのパッケージのもの ($VERSION、@ISA、@EXPORT ...)
package PvBase; sub base { "from base" }
package PvA; $VERSION = "1.5"; @ISA = ("PvBase"); @EXPORT_OK = ("helper"); %EXPORT_TAGS = (all => ["helper"]); $other = 5; @list = (1, 2);
sub helper { "helped" } sub count { $count++ } sub get { $count }
package main;
print "package vars: ", join(" ", $PvA::VERSION, "@PvA::ISA", "@PvA::EXPORT_OK", join(",", keys %PvA::EXPORT_TAGS), $PvA::other, "@PvA::list"), "\n";
print "main is clean: ", join(",", map { defined $_ ? "set" : "undef" } $main::VERSION, $main::other), " ", scalar(@main::ISA), scalar(@main::list), "\n";
print "inheritance and VERSION: ", PvA->base, " ", PvA->VERSION, "\n";
PvA::count() for 1 .. 3; our $count = 100; print "separate counters: ", PvA::get(), " $count $PvA::count\n";
# main が our で宣言した名前は、あとのパッケージからも main のものとして見える
use strict;
our $shared = "main value"; our @items = (1, 2);
package PvUser; sub get { "$shared @items" } sub set { $shared = "changed"; push @items, 3 }
package main;
PvUser::set(); print "our in main: ", PvUser::get(), " | $main::shared | ", (defined $PvUser::shared ? "copy" : "no copy"), "\n";
# 特別な変数はどのパッケージでも main のもの
package PvSp; sub f { local $_ = "u"; my @a = ("x"); "$_ $0" eq "u $0" ? "ok" : "bad" } sub env { exists $ENV{PATH} || 1 ? scalar(@ARGV) : -1 }
package main; print "special vars: ", PvSp::f(), " ", PvSp::env(), "\n";
