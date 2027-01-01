use strict;
use warnings;

# Without Compress::Zlib: no external gzip unless asked for.

print "1..4\n";

sub ok
{
    my ($no, $ok) = @_ ;
    print "ok $no\n" if $ok ;
    print "not ok $no\n" unless $ok ;
}

unshift @INC, sub { die "no $_[1] here\n" if $_[1] eq "Compress/Zlib.pm"; return };

require IO::Zlib;

ok(1, !IO::Zlib::has_Compress_Zlib());

my $no = qr/: no Compress::Zlib and no external gzip \(no Compress\/Zlib\.pm here\)/;

eval { IO::Zlib->import };
ok(2, $@ =~ /^IO::Zlib::import$no/);

eval { IO::Zlib->new("missing_$$.gz", "wb") };
ok(3, $@ =~ /^new$no/ && !-e "missing_$$.gz");

eval { IO::Zlib->import(":gzip_external" => 1) };
ok(4, !$@ && IO::Zlib::gzip_used());
