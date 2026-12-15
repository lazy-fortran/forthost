module forthost_kind
    !! Document kinds. An engine reads, edits and writes one file format
    !! without UI; a kind adds its view, drawn into the current FortUI frame,
    !! and the commands it offers. Kinds bind no keys or gestures: a host
    !! binds the commands to menus and toolbars (standalone applications) or
    !! to typing, voice and pen (FortShell).
    use fortstd, only: status_t, status_fail, STD_ERR_UNSUPPORTED
    implicit none
    private

    type, public :: command_t
        !! A command a kind offers: stable id (`view.zoom_in`), label, icon
        !! name (freedesktop naming), default shortcut, state.
        character(len=64) :: id = "", icon = "", shortcut = ""
        character(len=96) :: label = ""
        logical :: enabled = .true., checked = .false.
    end type command_t

    type, public :: target_t
        !! What a request points at: a part of the document and a range in it
        !! (bytes of a source, a paragraph and offset, a cell range, a slide).
        integer :: part = 0, first = 0, last = 0
    end type target_t

    type, public :: operation_t
        !! A typed edit an engine accepts: its name and arguments as JSON.
        character(len=64) :: name = ""
        character(len=:), allocatable :: args
    end type operation_t

    type, abstract, public :: engine_t
    contains
        procedure(open_i), deferred :: open
        procedure :: save => engine_save
        procedure :: context => engine_context
        procedure :: operations => engine_operations
        procedure :: apply => engine_apply
    end type engine_t

    type, abstract, extends(engine_t), public :: kind_t
    contains
        procedure(view_i), deferred :: view
        procedure :: commands => kind_commands
        procedure :: run => kind_run
    end type kind_t

    abstract interface
        subroutine open_i(self, path, st)
            import :: engine_t, status_t
            class(engine_t), intent(inout) :: self
            character(*), intent(in) :: path
            type(status_t), intent(out) :: st
        end subroutine open_i

        subroutine view_i(self, id)
            !! Compose the kind's view into the current frame under `id`.
            import :: kind_t
            class(kind_t), intent(inout) :: self
            character(*), intent(in) :: id
        end subroutine view_i
    end interface

contains

    subroutine engine_save(self, path, st)
        !! Write the document; engines that cannot write leave this unsupported.
        class(engine_t), intent(inout) :: self
        character(*), intent(in) :: path
        type(status_t), intent(out) :: st
        st = status_fail(STD_ERR_UNSUPPORTED, "saving is not supported for " // path)
    end subroutine engine_save

    function engine_context(self, target) result(text)
        !! The target as text with anchors, for a model to read.
        class(engine_t), intent(in) :: self
        type(target_t), intent(in) :: target
        character(len=:), allocatable :: text
        text = ""
    end function engine_context

    function engine_operations(self) result(ops)
        !! The edits the engine accepts; none for a reader.
        class(engine_t), intent(in) :: self
        type(operation_t), allocatable :: ops(:)
        allocate (ops(0))
    end function engine_operations

    subroutine engine_apply(self, op, st)
        !! Apply one operation, as one undo step.
        class(engine_t), intent(inout) :: self
        type(operation_t), intent(in) :: op
        type(status_t), intent(out) :: st
        st = status_fail(STD_ERR_UNSUPPORTED, "operation " // trim(op%name) // " is not supported")
    end subroutine engine_apply

    function kind_commands(self) result(cmds)
        class(kind_t), intent(in) :: self
        type(command_t), allocatable :: cmds(:)
        allocate (cmds(0))
    end function kind_commands

    subroutine kind_run(self, id, st)
        !! Carry out command `id`.
        class(kind_t), intent(inout) :: self
        character(*), intent(in) :: id
        type(status_t), intent(out) :: st
        st = status_fail(STD_ERR_UNSUPPORTED, "command " // id // " is not supported")
    end subroutine kind_run

end module forthost_kind
