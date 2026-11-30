# misc utility functions for portage's bashrc
# meant to be sourced in global scope in /etc/portage/bashrc
#
# example bashrc:
#
# source /usr/share/sysbits/portage/bashrc-utils.sh
#
# # do some extra setup
# function pre_pkg_setup() {
#        # setup environment
#        brc_build_env_setup
#
#        # print flags
#        brc_build_info
# }

# helper to check is a config variable is truthy
# default value can be provided, if not empty -> false
function brc_truthy() {
    if (( ${#} < 1 )) || (( ${#} > 2 )); then
        die "Usage: ${FUNCNAME[0]} VARIABLE [default]"
    fi

    local variable="${1}"
    local default="${2:-false}"

    local value
    # scary eval but brc_truthy should only be used internally
    eval "value=\"\${${variable}:-${default}}\""

    case "${value,,}" in
        1|true|yes|y) return 0 ;;
        0|false|no|n) return 1 ;;
        *) ewarn "Unknown value for ${variable}: ${value}" ;;
    esac
}

# helper to check if a dep is installed
# $1 is the cmd to check
# $2 is an optional package name to print in warning
function brc_check_dep() {
    local cmd="${1}"
    local pkg="${2:-}"

    if ! command -v "${cmd}" &>/dev/null; then
        if [[ -n "${pkg}" ]]; then
            ewarn "${FUNCNAME[1]} requires perl from ${pkg}"
        else
            ewarn "${FUNCNAME[1]} requires perl"
        fi
        return 1
    fi

    return 0
}

function brc_cond_steve_info() {
    if [[ "${MAKEFLAGS}" == *'--jobserver-auth=fifo:/dev/steve'* ]]; then
        einfo "Jobserver: $(steve --version) with $(stevie --get-jobs) jobs"
    fi
}

# print the current build environment
function brc_build_info() {
    einfo "=== Portage Info ==="
    einfo "Version: $(ebuild --version)"
    einfo "FEATURES: ${FEATURES}"
    einfo "=== Compiler Info ==="
    einfo "CC: $(${CC} --version | head -1)"
    einfo "CXX: $(${CXX} --version | head -1)"
    einfo "CPP: $(${CPP} --version | head -1)"
    einfo "RUSTC: $(rustc --version | head -1)"
    einfo "FC: $(${FC} --version | head -1)"
    einfo "F77: $(${F77} --version | head -1)"
    einfo "LD: $(${LD} --version | head -1)"
    einfo "CFLAGS: ${CFLAGS}"
    einfo "CXXFLAGS: ${CXXFLAGS}"
    einfo "OBJCFLAGS: ${OBJCFLAGS}"
    einfo "OBJCXXFLAGS: ${OBJCXXFLAGS}"
    einfo "FCFLAGS: ${FCFLAGS}"
    einfo "F77FLAGS: ${F77FLAGS}"
    einfo "RUSTFLAGS: ${RUSTFLAGS}"
    einfo "LDFLAGS: ${LDFLAGS}"
    einfo "=== Build Tools Info ==="
    einfo "MAKEOPTS: ${MAKEOPTS}"
    einfo "MAKEFLAGS: ${MAKEFLAGS}"
    brc_cond_steve_info
    einfo "=== Misc Info ==="
    einfo "LD_PRELOAD: ${LD_PRELOAD}"
}

# mangle *FLAGS
# by default appends flags unless --reset is given
# in which case old flags are cleared and replaced
# $1 - flag family (c/cxx/objc/objcxx/fc/f77/rust/ld)
#      there also are shorthands for
#        c-common - {,obj}c{,xx}
#        f-common - f{c,77}
#        common   - both of the above
#      and pseudo families llvm, gnu (defined as LLVM_FAMILIES, GNU_FAMILIES)
# $2+ - flags
function brc_mangle_flags() {
    local reset='false'
    local family
    local -a flags
    while (( ${#} > 0 )); do
        case "${1}" in
            --reset) reset=true ;;
            *)
                # break after first positional argument
                family="${1}"
                shift
                flags+=( "${@}" )
                break
                ;;
        esac
        shift
    done

    if (( ${#flags[@]} == 0 )); then
        die "Usage: ${FUNCNAME[0]} [--reset] family flags..."
    fi

    local reset_arg
    if [[ "${reset}" == true ]]; then
        reset_arg="--reset"
    fi

    local flagvar
    case "${family}" in
        c) flagvar=CFLAGS ;;
        cxx) flagvar=CXXFLAGS ;;
        objc) flagvar=OBJCFLAGS ;;
        objcxx) flagvar=OBJCXXFLAGS ;;
        fc) flagvar=FCFLAGS ;;
        f77) flagvar=F77FLAGS ;;
        rust) flagvar=RUSTFLAGS ;;
        ld) flagvar=LDFLAGS ;;
        c-common)
            "${FUNCNAME[0]}" ${reset_arg} c "${flags[@]}"
            "${FUNCNAME[0]}" ${reset_arg} cxx "${flags[@]}"
            "${FUNCNAME[0]}" ${reset_arg} objc "${flags[@]}"
            "${FUNCNAME[0]}" ${reset_arg} objcxx "${flags[@]}"
            return
            ;;
        f-common)
            "${FUNCNAME[0]}" ${reset_arg} fc "${flags[@]}"
            "${FUNCNAME[0]}" ${reset_arg} f77 "${flags[@]}"
            return
            ;;
        common)
            "${FUNCNAME[0]}" ${reset_arg} c-common "${flags[@]}"
            "${FUNCNAME[0]}" ${reset_arg} f-common "${flags[@]}"
            return
            ;;
        llvm)
            for family in ${LLVM_FAMILIES}; do
                "${FUNCNAME[0]}" ${reset_arg} "${family}" "${flags[@]}"
            done
            return
            ;;
        gnu)
            for family in ${GNU_FAMILIES}; do
                "${FUNCNAME[0]}" ${reset_arg} "${family}" "${flags[@]}"
            done
            return
            ;;
        *) die "${FUNCNAME[0]}: invalid flag family: ${family}" ;;
    esac

    if [[ -z "${flagvar}" ]]; then
        die "flagvar is unset"
    fi

    if [[ "${reset}" == true ]]; then
        eval "${flagvar}=\"${flags[*]}\""
    else
        eval "${flagvar}+=\" ${flags[*]}\""
        eval "${flagvar}=\"\${${flagvar}# }\""
    fi
}

# match CC and prepend its path in PATH
# - useful if clang is requested via CC
#   but build scripts use generic CHOST-cc
# - fixes full LLVM toolchain to clang's version
#   i.e. CC=clang-19 will auto-select ld.lld-19
# - doesn't do anything if CC is not clang
#   or a specific path
function brc_prepend_llvm_path() {
    # nop if non-clang
    case "${CC}" in
        *clang*) ;;
        */*)
            einfo "CC (${CC}) looks like a specific path - leaving PATH alone"
            return
            ;;
        *)
            einfo "CC (${CC}) not clang - leaving PATH alone"
            return
            ;;
    esac

    einfo "Prepending ${CC}s directory in PATH..."

    # grab CCs PATH
    local ccpath
    ccpath="$(type -p "${CC}")"
    ccpath="${ccpath%/*}"
    if [[ -z "${ccpath}" ]]; then
        ewarn "Could not resolve ${CC} - leaving PATH as is"
    fi

    # create new path
    local -a oldpath
    local dir newpath
    IFS=':' read -ra oldpath <<<"${PATH}"
    newpath+="${ccpath}"
    for dir in "${oldpath[@]}"; do
        if [[ "${dir}" == "${ccpath}" ]]; then
            continue
        fi
        newpath+=":${dir}"
    done

    einfo "Old: ${PATH}"
    einfo "New: ${newpath}"
    export PATH="${newpath}"
}

# setup build environment
# base *FLAGS are set in make.conf and expanded here
# configuration options (true/false):
# PREPEND_LLVM_PATH (default true):
#   - prepend PATH of the current clang binary (only if CC is clang(-*))
# ENABLE_MOLD (default false):
#   - use mold linker for linking
# ENABLE_LTO (default false):
#   - enable link time optimization
# ENABLE_ICF (default false):
#   - enable identical code folding (requires LLVM toolchain)
# ENABLE_MIMALLOC (default false):
#   - LD_PRELOAD libmimalloc.so
# ENABLE_POLLY (default false):
#   - enable LLVM polly
# ENABLE_BUILD_ID (default true):
#   - enable build id notes
# ENABLE_SCCACHE (default false):
#   - enable sccache for C/C++/Rust
# IGNORE_TC_LD_FORCE_BFD (default false):
#   - make tc-ld-force-bfd a no-op
# BUILD_PRETTY (default true):
#   - enable eyecandy for the build progress like colour, progress bars etc
# BUILD_VERBOSE (default false):
#   - enable verbose builds (default in vanilla portage)
function brc_build_env_setup() {
    # explicitly set defaults if not set
    # these come from toolchain-funcs.eclass
    : "${CC:=gcc}"
    : "${CXX:=g++}"
    : "${CPP:="${CC} -E"}"
    : "${LD:=ld}"

    # setup fortran compiler to match CC unless set already
    if [[ -z "${FC}" ]] \
        && [[ "${CC##*/}" == *clang* ]] \
        && type -P flang-compat-wrapper >/dev/null \
        && type -P flang >/dev/null; then
        FC=flang-compat-wrapper
        F77=flang-compat-wrapper
    else
        # assume gfortran is used (toolchain-funcs.eclass default)
        : "${FC:=gfortran}"
        : "${F77:=gfortran}"
    fi

    # auto detect compiler families
    LLVM_FAMILIES=""
    GNU_FAMILIES=""
    # CC -> c, objc
    case "${CC##*/}" in
        *clang*) LLVM_FAMILIES+=" c objc ";;
        *gcc*) GNU_FAMILIES+=" c objc ";;
        *) ewarn "Unknown CC: ${CC}";;
    esac
    # CXX -> cxx, objcxx
    case "${CXX##*/}" in
        *clang++*) LLVM_FAMILIES+=" cxx objcxx ";;
        *g++*) GNU_FAMILIES+=" cxx objcxx ";;
        *) ewarn "Unknown CXX: ${CXX}";;
    esac
    # FC -> fc, f77
    case "${FC##*/}" in
        *flang*) LLVM_FAMILIES+=" fc f77 ";;
        *gfortran*) GNU_FAMILIES+=" fc f77 ";;
        *) ewarn "Unknown FC: ${FC}";;
    esac

    # set rust linker to CC since the default-linker was changed to ${CHOST}-cc
    # which links to gcc... https://bugs.gentoo.org/951740
    # handled by cargo.eclass in most cases but useful in case it isn't used
    brc_mangle_flags rust "-C linker=${CC}"

    # prepend CC in PATH if we use clang so llvm-core/clang-toolchain-symlinks[native-symlinks]
    # actually does something
    if brc_truthy PREPEND_LLVM_PATH true; then
        brc_prepend_llvm_path
    fi
    unset PREPEND_LLVM_PATH;

    # BUILD_DEBUG essentially overrides the entire environment
    if brc_truthy BUILD_DEBUG; then
        COMMON_FLAGS="-Og -ggdb3 -pipe"
        # shellcheck disable=SC2034
        ENABLE_LTO=false
        # shellcheck disable=SC2034
        ENABLE_ICF=false
        # shellcheck disable=SC2034
        ENABLE_POLLY=false
    fi
    unset BUILD_DEBUG

    # apply common flags
    # XXX: --reset here to clear Gentoo's defaults
    # for e.g. CFLAGS
    if [[ -n "${COMMON_FLAGS}" ]]; then
        brc_mangle_flags --reset common "${COMMON_FLAGS}"
    fi

    # toggle ld.mold
    if brc_truthy ENABLE_MOLD; then
        export LD="ld.mold"
        brc_mangle_flags ld "-fuse-ld=mold"
        brc_mangle_flags rust "-C link-arg=-fuse-ld=mold"
    fi
    unset ENABLE_MOLD

    # toggle lto flags
    if brc_truthy ENABLE_LTO; then
        brc_mangle_flags llvm "-flto=thin"
        brc_mangle_flags gnu "-flto=auto"
        brc_mangle_flags rust "-C embed-bitcode=yes -C lto=thin"
        case "${LD##*/}" in
            ld.lld)
                brc_mangle_flags ld "-flto=thin"
                brc_mangle_flags rust "-C linker-plugin-lto"
                ;;
            ld.mold)
                brc_mangle_flags ld "-flto=thin"
                brc_mangle_flags rust "-C linker-plugin-lto=/usr/${CHOST}/binutils-bin/lib/bfd-plugins/LLVMgold.so"
                ;;
            ld.bfd|ld.gold)
                brc_mangle_flags ld "-flto=auto"
                brc_mangle_flags rust "-C linker-plugin-lto=/usr/${CHOST}/binutils-bin/lib/bfd-plugins/LLVMgold.so"
                ;;
            *)
                ewarn "Unknown LD: ${LD}"
                ;;
        esac
    fi
    unset ENABLE_LTO

    # toggle icf for supported linkers
    if brc_truthy ENABLE_ICF; then
        case "${LD##*/}" in
            ld.lld|ld.mold)
                brc_mangle_flags ld "-Wl,--icf=safe"
                brc_mangle_flags rust "-C link-arg=-Wl,--icf=safe"
                ;;
            ld.bfd|ld.gold) ;;
            *)
                ewarn "Unknown LD: ${LD}"
                ;;
        esac
    fi
    unset ENABLE_ICF

    # toggle preloading of libmimalloc.so
    if [[ "${ENABLE_MIMALLOC:-false}" == true ]]; then
        if has_version dev-libs/mimalloc; then
            export LD_PRELOAD="${LD_PRELOAD:+${LD_PRELOAD}:}libmimalloc.so"
        else
            ewarn "ENABLE_MIMALLOC is set but dev-libs/mimalloc isn't installed - ignoring"
        fi
    fi
    unset ENABLE_MIMALLOC

    # toggle polly flags
    if brc_truthy ENABLE_POLLY; then
        # plugin should be loaded via llvm-core/clang-runtime[polly]
        # default flags from https://github.com/CachyOS/kernel-patches/blob/master/6.16/misc/0001-clang-polly.patch
        brc_mangle_flags llvm "-mllvm -polly"
        brc_mangle_flags llvm "-mllvm -polly-ast-use-context"
        brc_mangle_flags llvm "-mllvm -polly-invariant-load-hoisting"
        brc_mangle_flags llvm "-mllvm -polly-loopfusion-greedy"
        brc_mangle_flags llvm "-mllvm -polly-run-inliner"
        brc_mangle_flags llvm "-mllvm -polly-vectorizer=stripmine"
        brc_mangle_flags llvm "-mllvm -polly-run-dce"
    fi
    unset ENABLE_POLLY

    # toggle build id
    if brc_truthy ENABLE_BUILD_ID true; then
        brc_mangle_flags ld "-Wl,--build-id"
    fi

    # if OVERRIDE_*FLAGS are set always apply those
    [[ -n "${OVERRIDE_COMMON_FLAGS}" ]] && brc_mangle_flags --reset common "${OVERRIDE_COMMON_FLAGS}"
    [[ -n "${OVERRIDE_CFLAGS}" ]] && brc_mangle_flags --reset c "${OVERRIDE_CFLAGS}"
    [[ -n "${OVERRIDE_CXXFLAGS}" ]] && brc_mangle_flags --reset cxx "${OVERRIDE_CXXFLAGS}"
    [[ -n "${OVERRIDE_OBJCFLAGS}" ]] && brc_mangle_flags --reset objc "${OVERRIDE_OBJCFLAGS}"
    [[ -n "${OVERRIDE_OBJCXXFLAGS}" ]] && brc_mangle_flags --reset objcxx "${OVERRIDE_OBJCXXFLAGS}"
    [[ -n "${OVERRIDE_FCFLAGS}" ]] && brc_mangle_flags --reset fc "${OVERRIDE_FCFLAGS}"
    [[ -n "${OVERRIDE_F77FLAGS}" ]] && F77brc_mangle_flags --reset f77 "${OVERRIDE_F77FLAGS}"
    [[ -n "${OVERRIDE_RUSTFLAGS}" ]] && brc_mangle_flags --reset rust "${OVERRIDE_RUSTFLAGS}"
    [[ -n "${OVERRIDE_LDFLAGS}" ]] && brc_mangle_flags --reset ld "${OVERRIDE_LDFLAGS}"

    # if EXTRA_*FLAGS are set append those - even after OVERRIDE_*FLAGS
    [[ -n "${EXTRA_COMMON_FLAGS}" ]] && brc_mangle_flags common "${EXTRA_COMMON_FLAGS}"
    [[ -n "${EXTRA_CFLAGS}" ]] && brc_mangle_flags c "${EXTRA_CFLAGS}"
    [[ -n "${EXTRA_CXXFLAGS}" ]] && brc_mangle_flags cxx "${EXTRA_CXXFLAGS}"
    [[ -n "${EXTRA_OBJCFLAGS}" ]] && brc_mangle_flags objc "${EXTRA_OBJCFLAGS}"
    [[ -n "${EXTRA_OBJCXXFLAGS}" ]] && brc_mangle_flags objcxxj "${EXTRA_OBJCXXFLAGS}"
    [[ -n "${EXTRA_FCFLAGS}" ]] && brc_mangle_flags fc "${EXTRA_FCFLAGS}"
    [[ -n "${EXTRA_F77FLAGS}" ]] && brc_mangle_flags f77 "${EXTRA_F77FLAGS}"
    [[ -n "${EXTRA_RUSTFLAGS}" ]] && brc_mangle_flags rust "${EXTRA_RUSTFLAGS}"
    [[ -n "${EXTRA_LDFLAGS}" ]] && brc_mangle_flags ld "${EXTRA_LDFLAGS}"


    # gcc workaround for bug #915389
    # (power/efficiency cores have different cache values)
    if [[ "${CATEGORY}/${PN}" == sys-devel/gcc ]]; then
        if command -v resolve-march-native >/dev/null; then
            einfo "Resolving -march=native to work around bug #915389..."
            local march_native
            case "${CC}" in
                *clang*) march_native="$(resolve-march-native --clang "${CC}")";;
                *gcc*) march_native="$(resolve-march-native --gcc "${CC}")";;
            esac
            CFLAGS="${CFLAGS//-march=native/"${march_native}"}"
            CXXFLAGS="${CXXFLAGS//-march=native/"${march_native}"}"
            OBJCFLAGS="${OBJCFLAGS//-march=native/"${march_native}"}"
            OBJCXXFLAGS="${OBJCXXFLAGS//-march=native/"${march_native}"}"
            FCFLAGS="${FCFLAGS//-march=native/"${march_native}"}"
            F77FLAGS="${F77FLAGS//-march=native/"${march_native}"}"
            LDFLAGS="${LDFLAGS//-march=native/"${march_native}"}"
        else
            ewarn "app-misc/resolve-march-native is needed to resolve -march=native"
        fi
    fi

    # re-export *FLAGS
    export CFLAGS CXXFLAGS OBJCFLAGS OBJCXXFLAGS FCFLAGS F77FLAGS RUSTFLAGS LDFLAGS

    # setup PATH for sccache if requested
    if brc_truthy ENABLE_SCCACHE; then
        if command -v sccache >/dev/null; then
            local sccache_wraps="/usr/lib/sccache/bin"
            export PATH="${sccache_wraps}:${PATH}"
            export RUSTC_WRAPPER="sccache"

            # some defaults for sccache
            # https://github.com/mozilla/sccache/blob/main/docs/Configuration.md
            : "${SCCACHE_IDLE_TIMEOUT:="10"}"
            : "${SCCACHE_MAX_FRAME_LENGTH:="104857600"}"
            : "${SCCACHE_DIR:="/var/cache/sccache"}"
            : "${SCCACHE_CACHE_SIZE:="75G"}"
            : "${SCCACHE_DIRECT:="true"}"

            # state tracker for pre_src_compile hook
            # shellcheck disable=SC2034
            BRC_SCCACHE_ENABLED=true

            export SCCACHE_IDLE_TIMEOUT SCCACHE_MAX_FRAME_LENGTH SCCACHE_DIR SCCACHE_CACHE_SIZE SCCACHE_DIRECT

            einfo "sccache enabled with the following parameters:"
            einfo "SCCACHE_IDLE_TIMEOUT: ${SCCACHE_IDLE_TIMEOUT}"
            einfo "SCCACHE_MAX_FRAME_LENGTH: ${SCCACHE_MAX_FRAME_LENGTH}"
            einfo "SCCACHE_DIR: ${SCCACHE_DIR}"
            einfo "SCCACHE_CACHE_SIZE: ${SCCACHE_CACHE_SIZE}"
            einfo "SCCACHE_DIRECT: ${SCCACHE_DIRECT}"
        else
            ewarn "Could not find sccache binary in PATH"
        fi
    fi
    unset ENABLE_SCCACHE

    # turn some eclass commands into no-ops
    if brc_truthy IGNORE_TC_LD_FORCE_BFD; then
        # shellcheck disable=SC2317,SC2329
        function tc-ld-force-bfd() {
            einfo 'tc-ld-force-bfd call ignored'
        }
    fi

    # setup make job counts
    : "${MAKEOPTS:="-j$(nproc)"}"

    local make_jobs="${MAKEOPTS}"
    make_jobs="${make_jobs##*-j}"
    make_jobs="${make_jobs##*--jobs}"
    make_jobs="${make_jobs%% *}"
    make_jobs="${make_jobs// /}"

    # only set steve jobs if no other portage job is running
    if [[ "${MAKEFLAGS}" == *'--jobserver-auth=fifo:/dev/steve'* ]]; then
        if ! find "${PORTAGE_TMPDIR:-/var/tmp}/portage" -mindepth 2 -maxdepth 2 -name '*.portage_lockfile' | grep -v -F "${CATEGORY}/.${P}"; then
            if (( make_jobs != "$(stevie --get-jobs)" )); then
                einfo "Resetting steve jobs to ${make_jobs}"
                stevie --set-jobs "${make_jobs}"
            fi
        fi
    fi

    # optionally limit
    if [[ -n "${MAX_MAKE_JOBS}" ]]; then
        # special "half nproc" value
        [[ "${MAX_MAKE_JOBS}" == "halfnproc" ]] && MAX_MAKE_JOBS="$(( $(nproc) / 2 ))"

        MAX_MAKE_JOBS="${MAX_MAKE_JOBS// /}"
        if (( make_jobs > MAX_MAKE_JOBS )); then
            MAKEOPTS="${MAKEOPTS//"-j${make_jobs}"/"-j${MAX_MAKE_JOBS}"}"
        fi

        if [[ "${MAKEFLAGS}" == *'--jobserver-auth=fifo:/dev/steve'* ]]; then
            make_jobs="$(stevie --get-jobs)"
            if (( make_jobs > MAX_MAKE_JOBS )); then
                einfo "Limiting steve jobs to ${MAX_MAKE_JOBS} (requested via MAX_MAKE_JOBS)"
                stevie --set-jobs "${MAX_MAKE_JOBS}"
            fi
        fi
    fi
    export MAKEOPTS

    # build system eyecandy (e.g. colours)
    if brc_truthy BUILD_PRETTY true; then
        # common make/ninja
        export CLICOLOR_FORCE="1"
        # cmake
        export CMAKE_MAKEFILE_GENERATOR="${CMAKE_MAKEFILE_GENERATOR:-ninja}"
        export CMAKE_WARN_UNUSED_CLI="OFF"
        export CMAKE_COLOR_DIAGNOSTICS="ON"
        # cargo
        export CARGO_TERM_COLOR="always"
        export CARGO_TERM_PROGRESS_WHEN="always"
        export CARGO_TERM_PROGRESS_WIDTH="${COLUMNS:-80}"
        # brc_prettify_ninja
        export BRC_PRETTIFY_NINJA="true"
    fi
    unset BUILD_PRETTY

    # build system verbosity
    if ! brc_truthy BUILD_VERBOSE; then
        # cmake
        export CMAKE_VERBOSE="OFF"
        # ninja
        export NINJA_VERBOSE="OFF"
        # meson
        export MESON_VERBOSE="OFF"
        # cargo
        export CARGO_TERM_QUIET="false"
        export CARGO_TERM_VERBOSE="false"
        # kbuild when using kernel-build.eclass
        if [[ -n "${_KERNEL_BUILD_ECLASS}" ]]; then
            export EXTRA_EMAKE="${EXTRA_EMAKE} V=0"
        fi
        # waf (e.g. samba)
        export WAF_VERBOSE="OFF"
    fi
    unset BUILD_VERBOSE
}

# pre_src_compile() hook to add
# S to SCCACHE_BASEDIRS
function brc_sccache_dynamic_basedirs() {
    if brc_truthy BRC_SCCACHE_ENABLED; then
        export SCCACHE_BASEDIRS="${SCCACHE_BASEDIRS:+"${SCCACHE_BASEDIRS}:"}${S}"
        einfo "SCCACHE_BASEDIRS: ${SCCACHE_BASEDIRS}"
    fi
}

# prettify ninja build output
# to be called in post_src_configure
function brc_prettify_ninja() {
    if ! brc_truthy BRC_PRETTIFY_NINJA; then
        return 0
    fi

    if [[ "${EBUILD_PHASE}" != configure ]]; then
        ewarn "${FUNCNAME[0]} called in ${EBUILD_PHASE}!"
        ewarn "Only supported in configure (post_src_configure)"
        return 1
    fi

    local prettifier="/usr/share/sysbits/portage/ninja_prettifier.pl"
    if [[ ! -f "${prettifier}" ]]; then
        ewarn "Could not find prettifier at ${prettifier}"
        return 1
    fi

    brc_check_dep perl dev-lang/perl || return 1
    brc_check_dep sponge sys-apps/moreutils || return 1

    local -a args
    # multibuild redirects output so ninja assumes the terminal is "dumb"
    if [[ -n "${_MULTIBUILD_ECLASS}" ]]; then
        args+=( --no-mangle-newlines )
    fi

    local build_ninja
    while IFS=$'\0' read -r -d $'\0' build_ninja; do
        einfo "Prettifying ${build_ninja}"
        ( perl -- "${prettifier}" "${args[@]}" < "${build_ninja}" || die ) | sponge "${build_ninja}"
    done < <(find "${WORKDIR}" '(' -name 'build.ninja' -or -name 'rules.ninja' ')' -type f -print0)
}
