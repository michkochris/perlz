#!/usr/bin/env perl
use strict;
use warnings;

# 1. Scalars ($): strings, ints, floats
my $name  = "perlz";
my $stage = 2;
print("Engine: $name (Stage $stage)\n");

# 2. Arrays (@): indexed lists
my @bins = ("miniperl", "perlz", "perlz-dynamic");
push(@bins, "libperlz.so");

for my $b (@bins) {
    print("  Binary: $b\n");
}

# 3. Hashes (%): key-value maps
my %arch = (
    "c_std"    => "C89",
    "license"  => "GPLv3",
    "symlinks" => 0
);

foreach my $k (sort(keys(%arch))) {
    print("  " . $k . " => " . $arch{$k} . "\n");
}

# 4. Subroutines (&)
sub add_nums {
    my $a = shift(@_);
    my $b = shift(@_);
    return $a + $b;
}

print("Sum: " . add_nums(10, 32) . "\n");
