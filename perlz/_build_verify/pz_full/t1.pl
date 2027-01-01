use File::Spec;
use File::Basename;
use Cwd;
my $p = File::Spec::catfile('alpha', 'beta', 'gamma.txt');
my $b = basename($p);
my $d = dirname($p);
my $c = getcwd();
print "FS:$p|$b|$d|$c\n";
