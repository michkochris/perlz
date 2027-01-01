use List::Util;
use Scalar::Util;
my $s = sum([10, 20, 12]);
my $mn = min([9, 3, 7]);
my $mx = max([9, 3, 7]);
my @u = uniq([1, 2, 1, 3, 2]);
my $n1 = looks_like_number('3.14');
my $n2 = looks_like_number('abc');
print "LU:$s:$mn:$mx:" . scalar(@u) . ":$n1:$n2\n";
