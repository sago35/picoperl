# panel25 の例 段階 1: sleep で L チカ。
use v5.40;
use Panel25;
use Time::HiRes qw(sleep);

while (1) {
    put_color('green');
    sleep 0.5;
    put_color('black');
    sleep 0.5;
}
