# Time::HiRes: time の空のプロトタイプ (time - $t が引き算として読まれる) と、小数の秒の sleep
use strict;
use warnings;
use Time::HiRes qw(time sleep);

print defined(prototype(\&Time::HiRes::time)) ? "time proto '" . prototype(\&Time::HiRes::time) . "'\n" : "time proto undef\n";
my $t = time;
sleep 0.2;
sleep(0.05);
my $d = time - $t;
print $d >= 0.2 && $d < 2 ? "slept ok\n" : "slept NG: $d\n";
print time - 1 < time ? "minus ok\n" : "minus NG\n";
my @a = (time, 1, 2);
print "list: ", scalar(@a), "\n";
my $s = time + 0;
print $s > 0 ? "plus ok\n" : "plus NG\n";

# 組み込みの sleep は perl と同じく整数の秒に切り捨てる
my $t0 = Time::HiRes::time();
my $r = CORE::sleep(0.9);
my $e = Time::HiRes::time() - $t0;
print "core sleep 0.9: returned $r, ", $e < 0.5 ? "no wait\n" : "waited $e\n";
print "core sleep 0: ", CORE::sleep(0), "\n";

# 引数なしの sleep は alarm などのイベントが来るまで待ち、待った秒数を返す
$SIG{ALRM} = sub { print "alarm\n" };
alarm 1;
my $w = CORE::sleep();
print "woke after $w\n";
alarm 1;
my $w2 = CORE::sleep(3);
print "sleep 3 woke after $w2\n";
print "sleep 1: ", CORE::sleep(1), "\n";

# Time::HiRes の sleep は待った秒数を小数で返す。引数なしは同じく alarm まで待つ
my $h = sleep(0.3);
print "hires sleep 0.3: ", ($h >= 0.29 && $h < 1 ? "ok" : "NG $h"), "\n";
alarm 1;
my $h2 = sleep();
print "hires sleep(): ", ($h2 >= 0.9 && $h2 < 2 ? "ok" : "NG $h2"), "\n";
