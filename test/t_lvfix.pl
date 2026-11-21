use strict; use warnings;
my $file = "test/io_tmp_lvfix.txt";
# chomp / chop に配列やリストへの代入を渡す
{ my @s = ("x\n", "y\n"); my $n = chomp(my @c = @s); print "chomp(my \@c = ...): [@c] $n [", join("|", map { s/\n/\\n/r } @s), "]\n";
  my @a; chomp(@a = ("p\n", "q\n")); my ($x, $y); chomp(($x, $y) = ("m\n", "n\n")); chomp(my ($p, $q) = ("1\n", "2\n")); chop(my @d = ("ab", "cd"));
  print "more: [@a][$x$y][$p$q][@d]\n";
  my %h = (a => "1\n", b => "2\n"); chomp(%h); my ($v, @w) = ("s\n", "t\n", "u"); my $cnt = chomp($v, @w); my $u; { no warnings; chomp($u); }
  print "hash and list: ", join(",", map { "$_=$h{$_}" } sort keys %h), " $cnt [$v@w] ", (defined $u ? "def" : "undef"), "\n"; }
# undef *name: その名前のスカラー・配列・ハッシュ・サブがなくなる
{ no strict; no warnings;
  our ($uv, @uv, %uv) = (1); @uv = (1, 2); %uv = (k => 1); our @other = (9); sub uv { "f" }
  undef *uv; print "undef *name: ", (defined $uv ? "v" : "-"), scalar(@uv), scalar(keys %uv), (defined &uv ? "f" : "-"), scalar(@other);
  $uv = 2; @uv = (3); eval q{ sub uv { "again" } }; print " $uv@uv ", uv(), "\n";
  sub ver2 { 2 } my $nm = "ver2"; undef *{$nm}; print "by name: ", (defined &ver2 ? "def" : "undef"), " ", (eval { ver2(); 1 } ? "called" : "died"), "\n"; }
# open(STDOUT, ...) / open(STDERR, ...): 標準のハンドルを別の出力先に開き直し、あとで戻す
{ open(my $save, ">&", \*STDOUT) or die; open(STDOUT, ">", $file) or die "reopen: $!"; print "to file\n"; printf "%s\n", "pf"; close(STDOUT);
  open(STDOUT, ">&", $save) or die; open(my $in, "<", $file) or die; my @l = <$in>; close $in; chomp @l; print "STDOUT to a file: [@l]\n"; }
{ open(my $save, ">&", \*STDERR) or die; open(STDERR, ">", $file) or die; warn "hidden\n"; print STDERR "printed\n"; close(STDERR);
  open(STDERR, ">&", $save) or die; open(my $in, "<", $file) or die; my @l = <$in>; close $in; chomp @l; print "STDERR to a file: [@l]\n"; }
{ my $buf = ""; { local *STDOUT; open(STDOUT, ">", \$buf) or die; print "captured\n"; close STDOUT; } print "local *STDOUT: $buf"; }
{ my $e = ""; { local *STDERR; open(STDERR, ">", \$e) or die; warn "w1\n"; print STDERR "p1\n"; } print "local *STDERR: ", $e =~ s/\n/|/gr, "\n"; }
unlink $file;
