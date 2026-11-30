# picoperl: this file is /main.pl on the PICOPERL USB drive.
# Edit it (or the modules under /lib) and save; the board reloads automatically.
#
# The default just prints "hello world!" on the USB serial console once a second
# (like tinygo's examples/serial). Open the CDC port with any terminal at any baud rate.
#
# For a keyboard, start from scripts/zero_kb02_keymap.pl in the repository;
# more examples are under workshop/.
use strict;

while (1) {
    print "hello world!\n";
    sleep 1;
}
