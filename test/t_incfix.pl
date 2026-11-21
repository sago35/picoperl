use strict; use warnings;
use lib "test/lib";
# %INC が「読み込み済み」の表: 自分で名前を入れれば use / require は読み込みをしない
BEGIN { package IncInline; $INC{"IncInline.pm"} = 1; sub hi { "hi" } }
use IncInline;
print "inline package: ", IncInline::hi(), " ", (require IncInline), "\n";
# require したモジュールは %INC に載り、消すと読み直せる
require TestMod;
my $r = require TestMod;
print "loaded: $r ", ($INC{"TestMod.pm"} =~ /TestMod\.pm$/ ? "path ok" : "bad path"), " ", scalar(grep { $_ eq "TestMod.pm" } keys %INC), "\n";
delete $INC{"TestMod.pm"}; { no warnings; require TestMod; } print "after delete: ", (exists $INC{"TestMod.pm"} ? "reloaded" : "missing"), "\n";
# 見つからないモジュールは %INC に残らない
print "missing: ", (eval { require No::Such::Mod; 1 } ? "loaded" : "failed"), " ", (exists $INC{"No/Such/Mod.pm"} ? "in INC" : "not in INC"), "\n";
# require strict; のように、プラグマを require してもよい
require strict; require warnings;
strict->import; warnings->unimport("once");
print "pragmas: ", join(",", grep { /^(strict|warnings)\.pm$/ } sort keys %INC), "\n";
