use FFI::C89;
my $r = FFI::C89::cdef_compile('struct Pair { int a; int b; };');
my $sz = FFI::C89::cdef_sizeof($r, 'Pair');
FFI::C89::cdef_destroy($r);
print "PZ_DYN_FFI:$sz\n";
