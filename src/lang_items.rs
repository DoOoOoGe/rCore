// os/src/lang_item.rs
use core::panic::PanicInfo;
use crate::sbi::shutdown;
use crate::println;

#[panic_handler]
fn panic(info: &PanicInfo) -> ! {
    if let Some(location) = info.location() {
        println!(
            "Kernel Panicked at {}:{} message: {}",
            location.file(),
            location.line(),
            info.message()
        );
    } else {
        println!("Kernel Panicked: {}", info.message());
    }
    shutdown(true);
}
