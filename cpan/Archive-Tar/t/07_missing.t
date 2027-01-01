use strict;
use warnings;
use Test::More;
use File::Spec;

# Without the modules of a format, a file that has it, or is to have it, is an
# error, and isn't taken for another format.

my %src;
BEGIN {
    $src{$_} = File::Spec->catfile(qw(t src short), $_) for qw(bar.tar foo.tgz foo.tbz);
    unshift @INC, sub {
        die "no $_[1] here\n" if $_[1] =~ m{^Compress/Raw/(?:Zlib|Bzip2)\.pm$};
        return;
    };
}
use Archive::Tar;

$Archive::Tar::WARN = 0;
ok(!Archive::Tar->has_zlib_support,  "no gzip");
ok(!Archive::Tar->has_bzip2_support, "no bzip2");

my $tar = Archive::Tar->new($src{"bar.tar"});
ok($tar, "a plain archive is read");
ok(Archive::Tar->new($src{"bar.tar"}, 1), "... with a compression asked for, too");

my $out = File::Spec->catfile("t", "missing_$$");
for ([gzip => "tgz", COMPRESS_GZIP, "Zlib"], [bzip2 => "tbz", COMPRESS_BZIP, "Bzip2"]) {
    my ($format, $ext, $compress, $module) = @$_;
    my $why = qr/^No support for $format, for .*no Compress\/Raw\/$module\.pm here/;

    ok(!Archive::Tar->iter($src{"foo.$ext"}), "$format isn't read");
    like(Archive::Tar->error, $why, "... and the message says why");

    ok(!$tar->write($out, $compress), "$format isn't written");
    like($tar->error, $why, "... and the message says why");
    ok(!-e $out, "... and no file is made");
}

done_testing;
