# 本体の修正の実機確認 その 2
# (chomp への代入、undef *name、STDOUT / STDERR の開き直し、定数の prototype、
#  組み込みと同名のメソッド、use / BEGIN の無名サブと構文エラー)
#
# シリアルで Enter を送るたびに一通り試して、結果 (ok / NG) と空きメモリを表示します。
# ドライブには fix_test2.txt を書いて、最後に消します。
#
# 見るところ:
#   - 各行が ok で、最後が "N ok, 0 NG" であること
#   - Enter を何度送っても "heap free" の before の値が変わらないこと
#
# 構文エラーでのリークの確認 (直す前は、保存のたびに数百バイトずつ減っていました):
#   main.pl の最後の行を壊して (括弧を 1 つ消すなど) 保存するとエラーが表示されます。
#   直して保存し直すと "running main.pl (heap free N bytes)" がまた出ます。
#   壊す、直すを 3 回ほど繰り返して、この N が変わらないことを見てください。
use strict;
use warnings;
use constant PICK => sub { $_[0] ? "yes" : "no" };       # use の中で作る無名サブ (リークの確認用)
use constant { LIMIT => 3, LABEL => sub { "label" } };
our $kept;
BEGIN { $kept = sub { 7 }; }

my ($ok, $ng);
sub check {
    my ($name, $got, $want) = @_;
    if ($got eq $want) { $ok++; print "ok   $name\n" }
    else { $ng++; print "NG   $name: got [$got], want [$want]\n" }
}
sub heap  { defined &Board::_heap_free ? Board::_heap_free() : 0 }
sub slurp { open(my $in, "<", $_[0]) or return "open failed: $!"; local $/; my $t = <$in>; close $in; $t =~ s/\n/|/g; $t }

package Reader;     # 組み込みと同じ名前のメソッド: 中の read / getc は組み込み関数
sub new  { my ($c, $f) = @_; open(my $fh, "<", $f) or die "open: $!"; bless { fh => $fh }, $c }
sub read { my $s = shift; read($s->{fh}, $_[0], $_[1]) }
sub getc { getc($_[0]{fh}) }
sub done { close $_[0]{fh} }

package main;
our ($uv, @uv, %uv);

sub run {
    ($ok, $ng) = (0, 0);
    my $before = heap();
    my $file = "fix_test2.txt";

    # chomp に配列・リストへの代入を渡す
    {   open(my $out, ">", $file) or die "open: $!"; print $out "one\ntwo\nthree\n"; close $out;
        open(my $in, "<", $file) or die "open: $!"; my $n = chomp(my @lines = <$in>); close $in;
        check("chomp(my \@lines = <\$fh>)", "$n @lines", "3 one two three");
        chomp(my ($p, $q) = ("a\n", "b\n")); my @c; chop(@c = ("xy", "zw"));
        check("  lists", "$p$q @c", "ab x z"); }

    # 組み込みと同名のメソッドと、read のバッファ
    {   my $r = Reader->new($file); my $buf; my $n = $r->read($buf, 5); my $c = $r->getc; $r->done;
        check("method named read", "$n [" . ($buf =~ s/\n/|/r) . "] $c", "5 [one|t] w"); }

    # undef *name
    {   no strict; no warnings;
        $uv = 1; @uv = (1, 2); %uv = (k => 1);
        undef *uv;
        *uv = sub { "sub" };
        my $had = defined &uv ? "f" : "-";
        undef *uv;
        check("undef *name", $had . (defined $uv ? "v" : "-") . scalar(@uv) . scalar(keys %uv) . (defined &uv ? "f" : "-"), "f-00-"); }

    # STDOUT / STDERR の開き直し
    {   open(my $save, ">&", \*STDOUT) or die "dup: $!";
        open(STDOUT, ">", $file) or die "reopen: $!"; print "to file\n"; printf "%s\n", "pf"; close(STDOUT);
        open(STDOUT, ">&", $save) or die "restore: $!";
        check("STDOUT to a file and back", slurp($file), "to file|pf|"); }
    {   my $e = ""; { local *STDERR; open(STDERR, ">", \$e) or die; warn "w1\n"; print STDERR "p1\n"; }
        check("STDERR to a variable", $e =~ s/\n/|/gr, "w1|p1|"); }
    print "     (this line must be visible: STDOUT is back on the serial port)\n";

    # use constant の定数
    {   my $p = prototype(\&PICK); my $q = prototype(\&check);
        check("prototype of a constant", (defined $p ? "[$p]" : "undef") . (defined $q ? "[$q]" : "undef"), "[]undef");
        check("subs made in use / BEGIN", PICK->(1) . " " . LABEL->() . " " . LIMIT . " " . $kept->(), "yes label 3 7"); }

    unlink $file;
    my $after = heap();
    print "$ok ok, $ng NG\n";
    print "heap free: $before before, $after after\n" if $before;
    print "press Enter to run again\n";
}

print "fix test 2: press Enter (heap free ", heap(), ")\n";
while (defined(my $l = <STDIN>)) { run() }
