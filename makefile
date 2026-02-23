TARGET  = plc_firmware
MCU     = -mcpu=cortex-m7 -mthumb -mfpu=fpv5-d16 -mfloat-abi=hard

CC      = arm-none-eabi-gcc
OBJCOPY = arm-none-eabi-objcopy
SIZE    = arm-none-eabi-size

# All your source files
SRCS  = platform/unverified/startup.c
SRCS += platform/unverified/clock_init.c
SRCS += platform/unverified/bsp_stm32f767.c
SRCS += src/main.c
SRCS += src/generated/plc_logic.c        # KaRaMeL output

# Include paths
INCS  = -Iplatform
INCS += -Ilib/cmsis/CMSIS/Core/Include
INCS += -Ilib/cmsis/Device/ST/STM32F7xx/Include

# Compiler flags
CFLAGS  = $(MCU) $(INCS)
CFLAGS += -DSTM32F767xx
CFLAGS += -O2 -Wall -fdata-sections -ffunction-sections
CFLAGS += -std=c11

# Linker flags
LDFLAGS  = $(MCU)
LDFLAGS += -T platform/unverified/STM32F767ZITx.ld
LDFLAGS += -Wl,--gc-sections
LDFLAGS += -nostdlib             # ← no libc, clean baremetal
LDFLAGS += -Wl,-Map=$(TARGET).map

OBJS = $(SRCS:.c=.o)

all: $(TARGET).elf $(TARGET).bin

$(TARGET).elf: $(OBJS)
	$(CC) $(OBJS) $(LDFLAGS) -o $@
	$(SIZE) $@

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

$(TARGET).bin: $(TARGET).elf
	$(OBJCOPY) -O binary $< $@

flash: $(TARGET).bin
	st-flash write $(TARGET).bin 0x8000000

clean:
	rm -f $(OBJS) $(TARGET).elf $(TARGET).bin $(TARGET).map
