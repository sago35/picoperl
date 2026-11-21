# 本体の修正の実機確認 その 3
# (%INC、tie したハッシュの参照のキー、前方宣言と prototype、パッケージの中のグローバル変数)
#
# シリアルで Enter を送るたびに一通り試して、結果 (ok / NG) と空きメモリを表示します。
# ドライブには何も書きません。
#
# 見るところ:
#   - 各行が ok で、最後が "N ok, 0 NG" であること
#   - Enter を何度送っても "heap free" の before の値が変わらないこと
use strict;
use warnings;
use Scalar::Util qw(set_prototype);

my ($ok, $ng);
sub check {
    my ($name, $got, $want) = @_;
    if ($got eq $want) { $ok++; print "ok   $name\n" }
    else { $ng++; print "NG   $name: got [$got], want [$want]\n" }
}
sub heap { defined &Board::_heap_free ? Board::_heap_free() : 0 }
sub sh   { my $p = prototype($_[0]); defined $p ? "[$p]" : "undef" }

# 同じファイルの中に書いたパッケージ: %INC に名前を入れれば use / require が通る
BEGIN { package Inline::Pkg; $INC{"Inline/Pkg.pm"} = 1; sub hi { "hi" } }
use Inline::Pkg;

# our も use strict も無いパッケージ: $VERSION / @ISA / 素のグローバルはそのパッケージのもの
{   package Animal; sub speak { "..." } sub kind { "animal" }
    package Dog; no strict;
    $VERSION = "1.5"; @ISA = ("Animal");
    sub speak { "woof" } sub count { $count++ } sub get { $count }
}
our $shared = "main value";                 # main が our で宣言した名前は、あとのパッケージからも main のもの
{   package Reader; sub get { $shared } sub set { $shared = $_[0] } }

package RefKeys;    # tie したハッシュ: 参照のキーが参照のまま渡る
sub TIEHASH  { bless { d => {}, k => {}, log => "" }, shift }
sub STORE    { my ($s, $k, $v) = @_; $s->{log} .= (ref($k) || "str") . " "; $s->{d}{$k} = $v; $s->{k}{$k} = $k }
sub FETCH    { $_[0]{d}{$_[1]} }
sub EXISTS   { $_[0]{log} .= ref($_[1]) ? "E:ref " : "E:str "; 1 }
sub FIRSTKEY { my @k = sort keys %{$_[0]{k}}; @k ? $_[0]{k}{$k[0]} : undef }
sub NEXTKEY  { my @k = sort keys %{$_[0]{k}}; for my $i (0 .. $#k - 1) { return $_[0]{k}{$k[$i + 1]} if $k[$i] eq "$_[1]" } undef }

package main;
sub fwd_only;                               # 宣言だけのサブ
sub fwd_proto ($$);                         # プロトタイプ付きの前方宣言
sub fwd_proto ($$) { $_[0] + $_[1] }

sub run {
    ($ok, $ng) = (0, 0);
    my $before = heap();

    check("inline package via %INC", Inline::Pkg::hi() . " " . (require Inline::Pkg), "hi 1");
    require strict; require warnings;
    check("require strict", join(",", grep { /^(strict|warnings)\.pm$/ } sort keys %INC), "strict.pm,warnings.pm");
    check("loaded modules are in %INC", (exists $INC{"Scalar/Util.pm"} ? "yes" : "no") . (exists $INC{"No/Such.pm"} ? "yes" : "no"), "yesno");

    check("package \$VERSION / \@ISA", Dog->VERSION . " " . Dog->kind . " " . Dog->speak . " " . (defined $main::VERSION ? "leak" : "clean"), "1.5 animal woof clean");
    {   no strict 'vars'; no warnings;
        my $start = Dog::get() || 0; Dog::count() for 1 .. 3;
        check("package counter", (Dog::get() - $start) . " " . (defined $main::count ? "leak" : "clean"), "3 clean"); }
    Reader::set("changed"); my $seen = Reader::get(); $shared = "main value";
    check("our in main seen from a package", $seen, "changed");

    {   tie my %h, "RefKeys"; my $r = [1, 2]; my $o = { a => 1 };
        $h{$r} = "arr"; $h{$o} = "hash"; $h{plain} = "p";
        my $e = exists($h{$r}) && exists($h{plain}) ? "both" : "missing";
        check("tied hash gets reference keys", tied(%h)->{log} . "$e $h{$r}", "ARRAY HASH str E:ref E:str both arr");
        my @k = keys %h;
        check("keys of a tied hash", scalar(@k) . " " . join(",", sort map { ref($_) || $_ } @k) . " " . scalar(grep { ref $_ eq "ARRAY" && $_->[1] == 2 } @k), "3 ARRAY,HASH,plain 1");
        untie %h; }

    {   my $s1 = sh("fwd_only"); set_prototype(\&fwd_only, '$$$'); my $s2 = sh("fwd_only"); set_prototype(\&fwd_only, undef);
        check("forward declarations", "$s1$s2" . sh("fwd_proto") . " " . fwd_proto(1, 2), 'undef[$$$][$$] 3');
        eval { &set_prototype("x", "") };
        check("set_prototype error", ($@ =~ /^set_prototype: not a reference/ ? "ok" : $@), "ok"); }

    my $after = heap();
    print "$ok ok, $ng NG\n";
    print "heap free: $before before, $after after\n" if $before;
    print "press Enter to run again\n";
}

print "fix test 3: press Enter (heap free ", heap(), ")\n";
while (defined(my $l = <STDIN>)) { run() }
