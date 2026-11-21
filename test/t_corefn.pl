use strict; use warnings;
# use constant の定数は、プロトタイプが空 ("") のサブ
{ package CfC; use constant FILE => 0; use constant RO => sub { 1 }; use constant { A => 1 }; use constant LST => (1, 2); sub plain { 1 } sub pe () { 5 } sub p2 ($$) { 1 }
  package main; sub sh { my $p = prototype($_[0]); defined $p ? "[$p]" : "undef" }
  print "prototype: ", join(" ", map { "$_=" . sh(CfC->can($_)) } qw(FILE RO A LST plain pe p2)), " ", sh("CfC::FILE"), sh(sub () { 1 }), sh(sub { 1 }), "\n";
  no strict "refs"; my @consts = grep { my $c = CfC->can($_); $c && defined prototype($c) && !length prototype($c) } sort keys %{"CfC::"}; print "constants of a package: @consts\n"; }
# 組み込みと同じ名前のメソッドの中では、その名前は組み込み関数 (IO::Handle の sub read { read(...) } の形)
{ package CfH; sub new { bless {}, shift }
  sub read { my $s = shift; open(my $f, "<", $0) or die; my $n = read($f, $_[0], 4); close $f; "read:$n" }
  sub getc { open(my $f, "<", $0) or die; my $c = getc($f); close $f; "getc:$c" }
  sub pipe { my $s = shift; CORE::pipe($_[0], $_[1]) ? "pipe" : "fail" }
  sub opendir { my $s = shift; opendir(my $d, "test") or die; closedir $d; "opendir" }
  package main; my $b; my $h = CfH->new; print "methods: ", $h->read($b), " [$b] ", $h->getc, " ", $h->pipe(my $r, my $w), " ", $h->opendir, "\n"; }
