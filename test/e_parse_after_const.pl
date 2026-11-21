# use / BEGIN の中で無名サブを作ったあとのコンパイルエラー: エラーを報告して終わる
# (無名サブを指す定数は残るので、その部分木は解放の一覧に残して最後に解放する)
use strict;
use constant RO => sub { 1 };
use constant { A => 1, B => sub { 2 } };
our $keep;
BEGIN { $keep = sub { 7 }; }
my @list = (1, 2, RO->(), [3, $undeclared_here]);
print "not reached\n";
