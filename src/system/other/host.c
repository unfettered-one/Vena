// Windows and Linux have no menu bar at the top of the screen. See src/system/host.blood.
#include <stdint.h>

void vena_mac_menus(const uint8_t *at, uint64_t len) { (void)at; (void)len; }
int vena_mac_picked(void) { return -1; }
uint32_t vena_mac_look(void) { return 1u << 24 | 0x4c8dff; }
uint64_t vena_mac_trash(const uint8_t *path, uint64_t len, uint8_t *out, uint64_t room) {
    (void)path; (void)len; (void)out; (void)room;
    return 0;
}
uint64_t vena_mac_resource_dir(uint8_t *out, uint64_t room) {
    (void)out; (void)room;
    return 0;
}
