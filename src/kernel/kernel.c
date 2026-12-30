void _start() {
    char* screen = (char*) 0xb8000;
    screen[0] = '*';
    screen[1] = 0x0f;
    while (1) {/* code */}
}
