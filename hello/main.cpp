#include <cstdint>
#include <stddef.h>

struct Io {
    static inline void out_b(uint16_t port, uint8_t val) {
        __asm__ __volatile__("outb %0, %1" : : "a"(val), "Nd"(port));
    }
    static inline uint8_t in_b(uint16_t port) {
        uint8_t ret;
        __asm__ __volatile__("inb %1, %0" : "=a"(ret) : "Nd"(port));
        return ret;
    }
};

class TextVram {
private:
    struct __attribute__((packed)) Cell {
        uint8_t ascii;
        uint8_t attribute;
    };
    volatile Cell* const vram = reinterpret_cast<volatile Cell*>(0xB8000);

public:
    static constexpr uint16_t WIDTH = 80;
    static constexpr uint16_t HEIGHT = 25;

    constexpr TextVram() = default;

    inline uint16_t get_cursor_index() const {
        uint16_t pos = 0;
        Io::out_b(0x3D4, 0x0E); pos |= static_cast<uint16_t>(Io::in_b(0x3D5)) << 8;
        Io::out_b(0x3D4, 0x0F); pos |= Io::in_b(0x3D5);
        return pos;
    }

    inline void move_cursor(uint16_t x, uint16_t y) const {
        uint16_t pos = y * WIDTH + x;
        Io::out_b(0x3D4, 0x0E); Io::out_b(0x3D5, static_cast<uint8_t>((pos >> 8) & 0xFF));
        Io::out_b(0x3D4, 0x0F); Io::out_b(0x3D5, static_cast<uint8_t>(pos & 0xFF));
    }

    inline void write(uint16_t x, uint16_t y, char c, uint8_t attr = 0x0F) {
        size_t idx = y * WIDTH + x;
        vram[idx].ascii = static_cast<uint8_t>(c);
        vram[idx].attribute = attr;
    }

    inline void copy_row(uint16_t dest_y, uint16_t src_y) {
        constexpr size_t ROW_SIZE = WIDTH * sizeof(Cell);
        void* dest = const_cast<Cell*>(&vram[dest_y * WIDTH]);
        const void* src = const_cast<const Cell*>(&vram[src_y * WIDTH]);
        __builtin_memcpy(dest, src, ROW_SIZE);
    }
};

class AppConsole {
private:
    TextVram tvram;
    
    uint16_t cx = 0;
    uint16_t cy = 0;
    uint8_t  attr = 0x0F;

public:
    constexpr AppConsole() = default;

    void init(uint8_t default_attr = 0x0F) {
        attr = default_attr;
        uint16_t pos = tvram.get_cursor_index();
        cx = pos % TextVram::WIDTH;
        cy = pos / TextVram::WIDTH;
    }

    void print(const char* str) {
        while (*str) {
            put_char(*str++);
        }
    }

    void put_char(char c) {
        if (c == '\n') {
            newline();
        } else if (c == '\r') {
            cx = 0;
        } else {
            tvram.write(cx, cy, c, attr);
            cx++;
            if (cx >= TextVram::WIDTH) {
                newline();
            }
        }
        tvram.move_cursor(cx, cy);
    }

private:
    void newline() {
        cx = 0;
        cy++;
        if (cy >= TextVram::HEIGHT) {
            for (uint16_t y = 0; y < TextVram::HEIGHT - 1; ++y) {
                tvram.copy_row(y, y + 1);
            }
            for (uint16_t x = 0; x < TextVram::WIDTH; ++x) {
                tvram.write(x, TextVram::HEIGHT - 1, ' ', attr);
            }
            cy = TextVram::HEIGHT - 1;
        }
    }
};

extern "C" int main();

int main() {
    AppConsole console;
    console.init();
    console.print("Hello from My C++ App (BIOS Mode)!\n");

    return 0;
}
