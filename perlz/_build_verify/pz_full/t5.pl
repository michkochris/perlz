use Digest::SHA qw(sha256_hex);
use Compress::Zstd qw(zstd_compress zstd_decompress);
my $s = 'omnivault_full_perlz';
my $rt = zstd_decompress(zstd_compress($s));
my $h = sha256_hex($s);
my $d = diff_unified("a\nb\n", "a\nc\n");
print "PZ_L0:" . (($rt eq $s) ? 1 : 0) . ':' . length($h) . ':' . ((length($d) > 0) ? 1 : 0) . "\n";
