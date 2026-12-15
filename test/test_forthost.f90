module test_kind_m
    !! A kind of plain text files for the test.
    use fortstd, only: status_t, read_file, bytes_to_str
    use iso_fortran_env, only: int8
    use forthost_kind, only: kind_t, command_t
    implicit none
    type, extends(kind_t) :: text_kind_t
        character(len=:), allocatable :: text
        integer :: views = 0
    contains
        procedure :: open => text_open
        procedure :: view => text_view
        procedure :: commands => text_commands
    end type text_kind_t
contains
    subroutine text_open(self, path, st)
        class(text_kind_t), intent(inout) :: self
        character(*), intent(in) :: path
        type(status_t), intent(out) :: st
        integer(int8), allocatable :: d(:)
        call read_file(path, d, st)
        if (st%ok()) self%text = bytes_to_str(d)
    end subroutine text_open
    subroutine text_view(self, id)
        class(text_kind_t), intent(inout) :: self
        character(*), intent(in) :: id
        if (len(id) > 0) self%views = self%views + 1
    end subroutine text_view
    function text_commands(self) result(cmds)
        class(text_kind_t), intent(in) :: self
        type(command_t), allocatable :: cmds(:)
        allocate (cmds(1))
        cmds(1) = command_t(id="edit.copy", label="Copy", icon="edit-copy", shortcut="mod+c")
        cmds(1)%enabled = len(self%text) > 0
    end function text_commands
    subroutine make_text(k)
        class(kind_t), allocatable, intent(out) :: k
        allocate (text_kind_t :: k)
    end subroutine make_text
end module test_kind_m

program test_forthost
    !! A registered kind opens files of its extension (in any case) and no
    !! others; its view, commands and the engine defaults answer.
    use fortstd, only: status_t, write_file, str_to_bytes
    use forthost
    use test_kind_m, only: text_kind_t, make_text
    implicit none
    class(kind_t), allocatable :: k
    type(status_t) :: st
    type(command_t), allocatable :: cmds(:)
    integer :: failures = 0
    character(len=256) :: base
    integer :: n
    call get_environment_variable("TMPDIR", base, n)
    if (n == 0) base = "/tmp"
    call write_file(trim(base) // "/forthost-test.TXT", str_to_bytes("hello"), st)
    call kind_register("txt", make_text)
    call check(kind_handles("notes.txt") .and. .not. kind_handles("notes.docx"), "extension lookup")
    call kind_open(trim(base) // "/forthost-test.TXT", k, st)
    call check(st%ok(), "a .TXT file opens as the text kind")
    call k%view("doc")
    cmds = k%commands()
    call check(size(cmds) == 1 .and. cmds(1)%id == "edit.copy" .and. cmds(1)%enabled, "commands")
    call k%save("x.txt", st)
    call check(.not. st%ok(), "saving defaults to unsupported")
    call check(size(k%operations()) == 0, "a reader offers no operations")
    select type (k)
    type is (text_kind_t)
        call check(k%text == "hello" .and. k%views == 1, "opened and viewed")
    end select
    call kind_open("notes.docx", k, st)
    call check(.not. st%ok(), "an unregistered extension is refused")
    if (failures > 0) error stop 1
    print '(a)', "forthost: all checks passed"
contains
    subroutine check(ok, what)
        logical, intent(in) :: ok
        character(*), intent(in) :: what
        if (ok) return
        failures = failures + 1
        print '(a)', "FAIL: " // what
    end subroutine check
end program test_forthost
