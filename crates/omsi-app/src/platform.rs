//! What depends on the computer's system, in one place.

use winit::event_loop::ActiveEventLoop;

/// End the session (and with it the program).
pub(crate) fn exit(event_loop: &ActiveEventLoop) {
    event_loop.exit();
}

/// The on-screen controls: `OMSI_TOUCH=1` shows them (for a touch screen, driven by `touch`
/// commands of `OMSI_INPUT`, or the mouse as a finger).
pub(crate) fn touch_controls() -> bool {
    omsi_cfg::flags::OMSI_TOUCH.is_set()
}

/// Show a saved file in the system's file browser, selected (Finder, Explorer; the folder
/// on Linux).
pub(crate) fn reveal(path: &std::path::Path) {
    #[cfg(target_os = "macos")]
    let _ = std::process::Command::new("open").arg("-R").arg(path).spawn();
    #[cfg(target_os = "windows")]
    let _ = std::process::Command::new("explorer").arg(format!("/select,{}", path.display())).spawn();
    #[cfg(all(unix, not(target_os = "macos")))]
    let _ = std::process::Command::new("xdg-open").arg(path.parent().unwrap_or(path)).spawn();
}

pub(crate) fn surface_size(window: &winit::window::Window) -> winit::dpi::PhysicalSize<u32> {
    window.inner_size()
}
