/* Parent dgo_dispatch already saved LR and x20 is the current release
 * manager. Keep the original result for all ordinary/bypass cases.
 * Bit 31 is private to this entry; a deferred press can never reach
 * PrepareRelease from here. Slot 11 always repeats shooting_guard. */
.section .first,"ax"
.global first_drive
first_drive:
    bl return_guard
    tbz w0, #31, .Lresume
    tbnz w0, #10, .Lpressure
    b first_register
.Lpressure:
    b first_pressure
.Lresume:
    b first_resume
