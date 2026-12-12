// glibc 2.28 compatibility shim for building charmvz-cpp on Kabre.
//
// Kabre login nodes run AlmaLinux 9.7 with glibc 2.34; the kura compute nodes
// run AlmaLinux 8.10 with glibc 2.28. Binaries have to run on the compute
// nodes, so 2.28 is the target.
//
// The conda-forge toolchain in use is gcc 16, whose libstdc++ headers inline
// shared_ptr reference counting that reads __libc_single_threaded. That object
// is a glibc 2.32 addition and does not exist in 2.28, so every translation
// unit touching a shared_ptr fails to link.
//
// Defining it here as 0 means "this process is not known to be single
// threaded", which makes libstdc++ take the atomic refcount path. That is
// precisely what a toolchain built against 2.28 would do, since the
// optimisation it guards did not exist yet, so this restores the platform's
// own behaviour rather than imposing a slower one. It matters for a timing
// measurement that the shim costs nothing the real platform would not.
extern "C" char __libc_single_threaded = 0;
