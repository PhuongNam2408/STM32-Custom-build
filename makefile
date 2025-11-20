# Makefile for STM32L4 (Windows-friendly)
STM32L4_INCS = STM32CubeL4\Drivers\CMSIS\Device\ST\STM32L4xx\Include
CMSIS_INCS = STM32CubeL4\Drivers\CMSIS\Include

ARCH = -mcpu=cortex-m4 -mthumb

CFLAGS = -g -O0 $(ARCH) -Wall
CFLAGS += -I${STM32L4_INCS} \
		  -I${CMSIS_INCS}
CFLAGS += -DSTM32L476xx

LDFLAGS = $(ARCH) -Wl,-Map,$(TARGET).map -Wl,--gc-sections

CC = arm-none-eabi-gcc
OBJCOPY = arm-none-eabi-objcopy
OBJDUMP = arm-none-eabi-objdump
SIZE = arm-none-eabi-size
READ_ELF = arm-none-eabi-readelf

LINKER_FILE = linker.ld
STARTUP_FILE = startup.s

SRCS = main.c ${STARTUP_FILE} system.c

TARGET = firmware

# ---------- Build rules ----------
all: $(TARGET).elf $(TARGET).bin $(TARGET).hex

# Link all object files
$(TARGET).elf: $(SRCS:.c=.o) $(SRCS:.s=.o)
	@echo [LD] Linking everything to $@...
	$(CC) $(CFLAGS) $(LDFLAGS) -T ${LINKER_FILE} -o $@ $(SRCS)
	$(SIZE) $@
	@powershell -ExecutionPolicy Bypass -File "$(CURDIR)\show_sections.ps1"

# compile C source
%.o: %.c
	@echo [CC] $<
	$(CC) $(CFLAGS) -c $< -o $@

# assemble ASM source
%.o: %.s
	@echo [AS] $<
	$(CC) $(CFLAGS) -c $< -o $@

$(TARGET).bin: $(TARGET).elf
	$(OBJCOPY) -O binary $< $@

$(TARGET).hex: $(TARGET).elf
	$(OBJCOPY) -O ihex $< $@

clean:
	rm -f *.o *.elf *.bin *.hex *.map
