package Time::HiRes;
# Fractional sleeps and time, like the core Time::HiRes.
#   use Time::HiRes qw(usleep sleep time);
#   usleep(100_000);   # microseconds (USB keeps running)
#   sleep(0.5);        # seconds, fractional
#   time();            # seconds since boot as a float
# The builtin `sleep` truncates to whole seconds, as in perl.
use strict;
use Exporter 'import';
our @EXPORT_OK = qw(usleep sleep time);

sub usleep { my $us = shift; return $us >= 1000 ? Time::HiRes::_sleep_ms(int($us / 1000)) + Time::HiRes::_usleep($us % 1000) : Time::HiRes::_usleep($us) }
sub sleep  { return CORE::sleep() unless @_; my $t0 = Time::HiRes::_time_ms(); Time::HiRes::_sleep_ms(int($_[0] * 1000)); return (Time::HiRes::_time_ms() - $t0) / 1000 }
sub time () { return Time::HiRes::_time_ms() / 1000 }

1;
