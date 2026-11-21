use strict; use warnings;
# tie したハッシュのメソッドには、参照のキーが参照のまま渡る (ふつうのハッシュでは文字列になる)
{ package TkH; sub TIEHASH { bless { d => {}, k => {}, log => [] }, shift }
  sub STORE { my ($s, $k, $v) = @_; push @{$s->{log}}, (ref($k) || "plain") . "=$v"; $s->{d}{$k} = $v; $s->{k}{$k} = $k }
  sub FETCH { my ($s, $k) = @_; push @{$s->{log}}, "F:" . (ref($k) || "plain"); $s->{d}{$k} }
  sub EXISTS { ref($_[1]) || "plain" } sub DELETE { my $r = ref($_[1]) || "plain"; delete $_[0]{d}{$_[1]}; delete $_[0]{k}{$_[1]}; $r }
  sub FIRSTKEY { my @k = sort keys %{$_[0]{k}}; @k ? $_[0]{k}{$k[0]} : undef }
  sub NEXTKEY { my @k = sort keys %{$_[0]{k}}; for my $i (0 .. $#k) { return $i < $#k ? $_[0]{k}{$k[$i + 1]} : undef if $k[$i] eq "$_[1]" } undef }
  package main;
  tie my %x, "TkH"; my $r = [1, 2]; my $h = { a => 1 };
  $x{$r} = 5; $x{str} = 6; my $v = $x{$r}; $x{$h} .= "z"; $x{$r}++;
  print "methods: ", join(",", @{tied(%x)->{log}}), "\n";
  print "exists / delete: ", exists($x{$r}), " ", exists($x{str}), " ", delete($x{$h}), "\n";
  my @k = keys %x; print "keys: ", scalar(@k), " ", join(",", sort map { ref($_) || $_ } @k), " ", scalar(grep { ref $_ eq "ARRAY" && $_->[1] == 2 } @k), " ", scalar(keys %x), "\n";
  my %plain; $plain{$r} = 1; my ($pk) = keys %plain; print "plain hash: ", (ref($pk) ? "ref" : "string"), "\n"; }
# 宣言だけのサブと prototype / set_prototype
{ use Scalar::Util qw(set_prototype);
  sub sh { my $p = prototype($_[0]); defined $p ? "[$p]" : "undef" }
  sub tk_stub; my $s1 = sh("tk_stub"); set_prototype(\&tk_stub, '$$$');
  sub tk_decl ($$$$); my $s2 = sh("tk_decl"); set_prototype(\&tk_decl, '\%');
  print "forward declarations: $s1", sh("tk_stub"), $s2, sh("tk_decl"), sh(\&tk_decl), "\n";
  sub tk_later ($$); print "declared then defined: ", prototype("tk_later"), " ", tk_later(1, 2), "\n"; sub tk_later ($$) { $_[0] + $_[1] }
  eval { &set_prototype("f", "") }; my $m1 = $@ =~ /^set_prototype: not a reference/ ? "ok" : $@;
  eval { &set_prototype(\"f", "") }; my $m2 = $@ =~ /^set_prototype: not a subroutine reference/ ? "ok" : $@;
  print "errors: $m1 $m2\n"; }
