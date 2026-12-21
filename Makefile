BASE ?= arm-none-eabi

CC      = $(BASE)-gcc
LD      = $(BASE)-gcc
AS      = $(BASE)-as
OBJCOPY = $(BASE)-objcopy
OBJDUMP = $(BASE)-objdump
SIZE    = $(BASE)-size

GIT_REV = $(shell git rev-parse --short HEAD)
PRJ = firmware

SRC = hw/AT91SAM/Cstartup_SAM7.c hw/AT91SAM/hardware.c hw/AT91SAM/spi.c hw/AT91SAM/mmc.c hw/AT91SAM/at91sam_usb.c hw/AT91SAM/usbdev.c
SRC += main.c firmware.c fpga.c syscalls.c menu.c osd.c user_io.c user_io_hid.c hdd.c data_io.c idxfile.c ini_parser.c cue_parser.c mist_cfg.c arc_file.c font.c utils.c serial_sink.c diskio.c storage_control.c
SRC += usb/usb.c usb/max3421e.c usb/usb-max3421e.c usb/usbdebug.c usb/timer.c usb/hub.c usb/cdc_ecm.c
SRC += usb/hid.c usb/hidparser.c usb/hidquirks.c usb/joymapping.c usb/joystick.c state.c
SRC += usb/rtc.c usb/rtc/i2c-tiny.c usb/rtc/i2c-mcp2221.c usb/rtc/pcf85263.c usb/rtc/ds3231.c
SRC += FatFs/ff.c FatFs/ffunicode.c fat_compat.c
SRC += support/minimig/core.c support/minimig/boot.c support/minimig/config.c support/minimig/fdd.c support/minimig/menu.c
SRC += support/8bit/core.c support/8bit/idx_files.c support/pcecd.c support/neocd.c support/snes.c support/8bit/menu.c support/8bit/menu_info.c support/8bit/settings.c
SRC += support/tos.c support/acsi_hdc.c support/archie.c support/zx_col.c cdc_control.c
SRC += support/config_union.c
# SRC += usb/storage.c # -DUSB_STORAGE
# SRC += usb/pl2303.c # -DUSB_PL2303_CDC
# SRC += usb/asix.c # -DUSB_ASIX_NET

OBJ = $(SRC:.c=.o)
DEP = $(SRC:.c=.d)

LINKMAP = hw/AT91SAM/AT91SAM7S256-ROM.ld
LIBDIR  =

# Commandline options for each tool.
# for ESA11 add -DEMIST
DFLAGS  = -DCONFIG_ARCH_ARM -DCONFIG_ARCH_ARMV4TE -DGIT_REV=\"$(GIT_REV)\"
DFLAGS += -DMIST -DFF_FS_TINY=1 -DFF_MAX_LFN=80 -DFF_LFN_BUF=80 -DSECTOR_BUFFER_SIZE=4096
CFLAGS  = $(DFLAGS) -I. -Iusb -Iarch -Isupport -Ihw/AT91SAM -mcpu=arm7tdmi -mthumb-interwork -mthumb
CFLAGS += -Os --std=gnu99 -Wdouble-promotion -Wformat=2 -fsigned-char -fno-common -fno-strict-aliasing
AFLAGS  = -ahls -mcpu=arm7tdmi -mthumb-interwork
LFLAGS  = -mthumb-interwork -mthumb -nostartfiles -Wl,-Map,$(PRJ).map,--cref -T$(LINKMAP) $(LIBDIR)
LFLAGS += --specs=nano.specs --specs=nosys.specs
CPFLAGS = --output-target=ihex

MKUPG = mkupg

# Libraries.
LIBS  =

.PRECIOUS: %.d

# Our target.
all: $(PRJ).hex $(PRJ).upg

clean:
	rm -f *.d *.o *.hex *.elf *.map *.lst core *~ */*.d */*.o */*/*.d */*/*.o $(MKUPG) *.bin *.upg *.exe

INTERFACE=interface/ftdi/olimex-arm-usb-tiny-h.cfg
#INTERFACE=interface/busblaster.cfg
#INTERFACE=openocd/interface/esa11-ft4232-generic.cfg
ADAPTER_KHZ=10000

reset:
	openocd -f $(INTERFACE) -f target/at91sam7sx.cfg --command "adapter speed $(ADAPTER_KHZ); init; reset init; resume; shutdown"

$(MKUPG): $(MKUPG).c
	gcc  -o $@ $<

debug: $(PRJ).hex $(PRJ).upg $(PRJ).bin
	openocd -f $(INTERFACE) -f target/at91sam7sx.cfg --command 'adapter speed $(ADAPTER_KHZ); init; reset init; resume; \
	echo "*********************"; echo "Start GDB debug session with:"; echo "> gdb $(PRJ).elf"; echo "(gdb) target ext:3333"; echo "*********************"'

flash: $(PRJ).hex $(PRJ).upg $(PRJ).bin
	openocd -f $(INTERFACE) -f target/at91sam7sx.cfg --command "adapter speed $(ADAPTER_KHZ); init; reset init;  flash protect 0 0 7 off; sleep 1; arm7_9 fast_memory_access enable; flash write_bank 0 $(PRJ).bin 0x0; resume; shutdown"

flash_sam: $(PRJ).hex
	Sam_I_Am -x flash_sam_i_am

# Convert ELF binary to bin file.
$(PRJ).bin: $(PRJ).elf
	@$(OBJCOPY) -O binary $< $@

# Convert ELF binary to Intel HEX file.
$(PRJ).hex: $(PRJ).elf
	@$(OBJCOPY) $(CPFLAGS) $< $@

# Link - this produces an ELF binary.
$(PRJ).elf: crt.o $(OBJ)
	$(LD) $(LFLAGS) -o $@ $+ $(LIBS)
	$(SIZE) -B $@

$(PRJ).upg: $(PRJ).bin $(MKUPG)
	./$(MKUPG) $< $@ $(GIT_REV)

# Compile the C runtime.
crt.o: hw/AT91SAM/Cstartup.S
	$(AS) $(AFLAGS) -o $@ $< > crt.lst

%.o: %.c %.d
	$(CC) $(CFLAGS) -MMD -MP -c $< -o $@

%.d: ;

sections: $(PRJ).elf
	$(OBJDUMP) --section-headers $<

release:
	make $(PRJ).hex $(PRJ).bin $(PRJ).upg
	cp $(PRJ).hex $(PRJ).bin $(PRJ).upg ../bin/firmware

-include $(DEP)
