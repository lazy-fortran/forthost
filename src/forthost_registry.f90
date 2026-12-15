module forthost_registry
    !! Kinds by file extension: a host registers the kinds it offers and
    !! opens a file as the kind that reads it.
    use fortstd, only: status_t, status_fail, STD_ERR_UNSUPPORTED, to_lower
    use forthost_kind, only: kind_t
    implicit none
    private

    abstract interface
        subroutine make_i(k)
            import :: kind_t
            class(kind_t), allocatable, intent(out) :: k
        end subroutine make_i
    end interface

    type :: entry_t
        character(len=16) :: extension = ""
        procedure(make_i), pointer, nopass :: make => null()
    end type entry_t

    type(entry_t), allocatable, save :: entries(:)
    integer, save :: n_entries = 0

    public :: make_i, kind_register, kind_open, kind_handles

contains

    subroutine kind_register(extension, make)
        !! Files ending in `.extension` open as the kind that `make` creates.
        character(*), intent(in) :: extension
        procedure(make_i) :: make
        type(entry_t), allocatable :: grown(:)
        if (.not. allocated(entries)) allocate (entries(8))
        if (n_entries == size(entries)) then
            allocate (grown(2 * n_entries))
            grown(1:n_entries) = entries(1:n_entries)
            call move_alloc(grown, entries)
        end if
        n_entries = n_entries + 1
        entries(n_entries)%extension = to_lower(extension)
        entries(n_entries)%make => make
    end subroutine kind_register

    logical function kind_handles(path)
        character(*), intent(in) :: path
        kind_handles = find(path) > 0
    end function kind_handles

    subroutine kind_open(path, k, st)
        !! `path` opened as its kind.
        character(*), intent(in) :: path
        class(kind_t), allocatable, intent(out) :: k
        type(status_t), intent(out) :: st
        integer :: e
        e = find(path)
        if (e == 0) then
            st = status_fail(STD_ERR_UNSUPPORTED, "no kind opens " // path)
            return
        end if
        call entries(e)%make(k)
        call k%open(path, st)
    end subroutine kind_open

    integer function find(path) result(e)
        character(*), intent(in) :: path
        integer :: dot
        dot = index(path, ".", back=.true.)
        e = 0
        if (dot == 0) return
        do e = 1, n_entries
            if (entries(e)%extension == to_lower(path(dot + 1:))) return
        end do
        e = 0
    end function find

end module forthost_registry
