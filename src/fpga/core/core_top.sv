//
// User core top-level: Juno First (1983 Konami) for Analogue Pocket openFPGA
//
// Instantiated by the APF top-level: apf_top
//

`default_nettype none

module core_top (

//
// physical connections
//

///////////////////////////////////////////////////
// clock inputs 74.25mhz. not phase aligned, so treat these domains as asynchronous

input   wire            clk_74a, // mainclk1
input   wire            clk_74b, // mainclk1

///////////////////////////////////////////////////
// cartridge interface

// GBA AD[15:8]
inout   wire    [7:0]   cart_tran_bank2,
output  wire            cart_tran_bank2_dir,

// GBA AD[7:0]
inout   wire    [7:0]   cart_tran_bank3,
output  wire            cart_tran_bank3_dir,

// GBA A[23:16]
inout   wire    [7:0]   cart_tran_bank1,
output  wire            cart_tran_bank1_dir,

// GBA [7] PHI#, [6] WR#, [5] RD#, [4] CS1#/CS#
inout   wire    [7:4]   cart_tran_bank0,
output  wire            cart_tran_bank0_dir,

// GBA CS2#/RES#
inout   wire            cart_tran_pin30,
output  wire            cart_tran_pin30_dir,
output  wire            cart_pin30_pwroff_reset,

// GBA IRQ/DRQ
inout   wire            cart_tran_pin31,
output  wire            cart_tran_pin31_dir,

// infrared
input   wire            port_ir_rx,
output  wire            port_ir_tx,
output  wire            port_ir_rx_disable,

// GBA link port
inout   wire            port_tran_si,
output  wire            port_tran_si_dir,
inout   wire            port_tran_so,
output  wire            port_tran_so_dir,
inout   wire            port_tran_sck,
output  wire            port_tran_sck_dir,
inout   wire            port_tran_sd,
output  wire            port_tran_sd_dir,

///////////////////////////////////////////////////
// cellular psram 0 and 1 (unused - all ROM/RAM fits in M10K BRAM)

output  wire    [21:16] cram0_a,
inout   wire    [15:0]  cram0_dq,
input   wire            cram0_wait,
output  wire            cram0_clk,
output  wire            cram0_adv_n,
output  wire            cram0_cre,
output  wire            cram0_ce0_n,
output  wire            cram0_ce1_n,
output  wire            cram0_oe_n,
output  wire            cram0_we_n,
output  wire            cram0_ub_n,
output  wire            cram0_lb_n,

output  wire    [21:16] cram1_a,
inout   wire    [15:0]  cram1_dq,
input   wire            cram1_wait,
output  wire            cram1_clk,
output  wire            cram1_adv_n,
output  wire            cram1_cre,
output  wire            cram1_ce0_n,
output  wire            cram1_ce1_n,
output  wire            cram1_oe_n,
output  wire            cram1_we_n,
output  wire            cram1_ub_n,
output  wire            cram1_lb_n,

///////////////////////////////////////////////////
// sdram (unused)

output  wire    [12:0]  dram_a,
output  wire    [1:0]   dram_ba,
inout   wire    [15:0]  dram_dq,
output  wire    [1:0]   dram_dqm,
output  wire            dram_clk,
output  wire            dram_cke,
output  wire            dram_ras_n,
output  wire            dram_cas_n,
output  wire            dram_we_n,

///////////////////////////////////////////////////
// sram (unused)

output  wire    [16:0]  sram_a,
inout   wire    [15:0]  sram_dq,
output  wire            sram_oe_n,
output  wire            sram_we_n,
output  wire            sram_ub_n,
output  wire            sram_lb_n,

///////////////////////////////////////////////////
// vblank driven by dock for sync in a certain mode

input   wire            vblank,

///////////////////////////////////////////////////
// i/o to 6515D breakout usb uart

output  wire            dbg_tx,
input   wire            dbg_rx,

///////////////////////////////////////////////////
// i/o pads near jtag connector

output  wire            user1,
input   wire            user2,

///////////////////////////////////////////////////
// RFU internal i2c bus

inout   wire            aux_sda,
output  wire            aux_scl,

///////////////////////////////////////////////////
// RFU, do not use
output  wire            vpll_feed,

//
// logical connections
//

///////////////////////////////////////////////////
// video, audio output to scaler
output  wire    [23:0]  video_rgb,
output  wire            video_rgb_clock,
output  wire            video_rgb_clock_90,
output  wire            video_de,
output  wire            video_skip,
output  wire            video_vs,
output  wire            video_hs,

output  wire            audio_mclk,
input   wire            audio_adc,
output  wire            audio_dac,
output  wire            audio_lrck,

///////////////////////////////////////////////////
// bridge bus connection (synchronous to clk_74a)
output  wire            bridge_endian_little,
input   wire    [31:0]  bridge_addr,
input   wire            bridge_rd,
output  reg     [31:0]  bridge_rd_data,
input   wire            bridge_wr,
input   wire    [31:0]  bridge_wr_data,

///////////////////////////////////////////////////
// controller data
// key bitmap:
//   [0]  dpad_up      [4]  face_a      [8]  trig_l1     [12] trig_l3
//   [1]  dpad_down    [5]  face_b      [9]  trig_r1     [13] trig_r3
//   [2]  dpad_left    [6]  face_x      [10] trig_l2     [14] face_select
//   [3]  dpad_right   [7]  face_y      [11] trig_r2     [15] face_start
input   wire    [15:0]  cont1_key,
input   wire    [15:0]  cont2_key,
input   wire    [15:0]  cont3_key,
input   wire    [15:0]  cont4_key,
input   wire    [31:0]  cont1_joy,
input   wire    [31:0]  cont2_joy,
input   wire    [31:0]  cont3_joy,
input   wire    [31:0]  cont4_joy,
input   wire    [15:0]  cont1_trig,
input   wire    [15:0]  cont2_trig,
input   wire    [15:0]  cont3_trig,
input   wire    [15:0]  cont4_trig

);

// Not using IR port
assign port_ir_tx = 1'b0;
assign port_ir_rx_disable = 1'b1;

// Bridge endianness (big-endian APF default; handled by data_loader)
assign bridge_endian_little = 1'b0;

// Unused cartridge interface
assign cart_tran_bank3 = 8'hzz;
assign cart_tran_bank3_dir = 1'b0;
assign cart_tran_bank2 = 8'hzz;
assign cart_tran_bank2_dir = 1'b0;
assign cart_tran_bank1 = 8'hzz;
assign cart_tran_bank1_dir = 1'b0;
assign cart_tran_bank0 = 4'hf;
assign cart_tran_bank0_dir = 1'b1;
assign cart_tran_pin30 = 1'b0;
assign cart_tran_pin30_dir = 1'bz;
assign cart_pin30_pwroff_reset = 1'b0;
assign cart_tran_pin31 = 1'bz;
assign cart_tran_pin31_dir = 1'b0;

// Unused link port
assign port_tran_so = 1'bz;
assign port_tran_so_dir = 1'b0;
assign port_tran_si = 1'bz;
assign port_tran_si_dir = 1'b0;
assign port_tran_sck = 1'bz;
assign port_tran_sck_dir = 1'b0;
assign port_tran_sd = 1'bz;
assign port_tran_sd_dir = 1'b0;

// Unused PSRAM 0 & 1
assign cram0_a = 6'h0;
assign cram0_dq = {16{1'bZ}};
assign cram0_clk = 1'b0;
assign cram0_adv_n = 1'b1;
assign cram0_cre = 1'b0;
assign cram0_ce0_n = 1'b1;
assign cram0_ce1_n = 1'b1;
assign cram0_oe_n = 1'b1;
assign cram0_we_n = 1'b1;
assign cram0_ub_n = 1'b1;
assign cram0_lb_n = 1'b1;

assign cram1_a = 6'h0;
assign cram1_dq = {16{1'bZ}};
assign cram1_clk = 1'b0;
assign cram1_adv_n = 1'b1;
assign cram1_cre = 1'b0;
assign cram1_ce0_n = 1'b1;
assign cram1_ce1_n = 1'b1;
assign cram1_oe_n = 1'b1;
assign cram1_we_n = 1'b1;
assign cram1_ub_n = 1'b1;
assign cram1_lb_n = 1'b1;

// Unused SDRAM
assign dram_a = 13'h0;
assign dram_ba = 2'h0;
assign dram_dq = {16{1'bZ}};
assign dram_dqm = 2'h0;
assign dram_clk = 1'b0;
assign dram_cke = 1'b0;
assign dram_ras_n = 1'b1;
assign dram_cas_n = 1'b1;
assign dram_we_n = 1'b1;

// Unused SRAM
assign sram_a = 17'h0;
assign sram_dq = {16{1'bZ}};
assign sram_oe_n = 1'b1;
assign sram_we_n = 1'b1;
assign sram_ub_n = 1'b1;
assign sram_lb_n = 1'b1;

assign dbg_tx = 1'bZ;
assign user1 = 1'bZ;
assign aux_scl = 1'bZ;
assign vpll_feed = 1'bZ;

// Bridge read data mux
always @(*) begin
    casez (bridge_addr)
        32'hF8??????: bridge_rd_data = cmd_bridge_rd_data;
        default:      bridge_rd_data = 32'h0;
    endcase
end

///////////////////////////////////////////////////
// Host / Target APF Command Handler
///////////////////////////////////////////////////

wire        reset_n;
wire [31:0] cmd_bridge_rd_data;

wire        pll_all_locked = pll_core_locked & pll_snd_locked;
wire        status_boot_done  = pll_all_locked;
wire        status_setup_done = pll_all_locked;
wire        status_running    = reset_n;

wire        dataslot_requestread;
wire [15:0] dataslot_requestread_id;
wire        dataslot_requestread_ack = 1'b1;
wire        dataslot_requestread_ok  = 1'b1;

wire        dataslot_requestwrite;
wire [15:0] dataslot_requestwrite_id;
wire        dataslot_requestwrite_ack = 1'b1;
wire        dataslot_requestwrite_ok  = 1'b1;

wire        dataslot_allcomplete;

wire        savestate_supported   = 1'b0;
wire [31:0] savestate_addr        = 32'd0;
wire [31:0] savestate_size        = 32'd0;
wire [31:0] savestate_maxloadsize = 32'd0;

wire        savestate_start;
wire        savestate_start_ack  = 1'b0;
wire        savestate_start_busy = 1'b0;
wire        savestate_start_ok   = 1'b0;
wire        savestate_start_err  = 1'b0;

wire        savestate_load;
wire        savestate_load_ack   = 1'b0;
wire        savestate_load_busy  = 1'b0;
wire        savestate_load_ok    = 1'b0;
wire        savestate_load_err   = 1'b0;

wire        osnotify_inmenu;

wire  [9:0] datatable_addr = 10'd0;
wire        datatable_wren = 1'b0;
wire [31:0] datatable_data = 32'd0;
wire [31:0] datatable_q;

core_bridge_cmd icb (
    .clk                        (clk_74a),
    .reset_n                    (reset_n),

    .bridge_endian_little       (bridge_endian_little),
    .bridge_addr                (bridge_addr),
    .bridge_rd                  (bridge_rd),
    .bridge_rd_data             (cmd_bridge_rd_data),
    .bridge_wr                  (bridge_wr),
    .bridge_wr_data             (bridge_wr_data),

    .status_boot_done           (status_boot_done),
    .status_setup_done          (status_setup_done),
    .status_running             (status_running),

    .dataslot_requestread       (dataslot_requestread),
    .dataslot_requestread_id    (dataslot_requestread_id),
    .dataslot_requestread_ack   (dataslot_requestread_ack),
    .dataslot_requestread_ok    (dataslot_requestread_ok),

    .dataslot_requestwrite      (dataslot_requestwrite),
    .dataslot_requestwrite_id   (dataslot_requestwrite_id),
    .dataslot_requestwrite_ack  (dataslot_requestwrite_ack),
    .dataslot_requestwrite_ok   (dataslot_requestwrite_ok),

    .dataslot_allcomplete       (dataslot_allcomplete),

    .savestate_supported        (savestate_supported),
    .savestate_addr             (savestate_addr),
    .savestate_size             (savestate_size),
    .savestate_maxloadsize      (savestate_maxloadsize),

    .savestate_start            (savestate_start),
    .savestate_start_ack        (savestate_start_ack),
    .savestate_start_busy       (savestate_start_busy),
    .savestate_start_ok         (savestate_start_ok),
    .savestate_start_err        (savestate_start_err),

    .savestate_load             (savestate_load),
    .savestate_load_ack         (savestate_load_ack),
    .savestate_load_busy        (savestate_load_busy),
    .savestate_load_ok          (savestate_load_ok),
    .savestate_load_err         (savestate_load_err),

    .osnotify_inmenu            (osnotify_inmenu),

    .datatable_addr             (datatable_addr),
    .datatable_wren             (datatable_wren),
    .datatable_data             (datatable_data),
    .datatable_q                (datatable_q)
);

///////////////////////////////////////////////////
// Clock Domain Synchronizers (clk_74a -> clk_sys)
///////////////////////////////////////////////////

wire osnotify_inmenu_s;
wire reset_n_s;
wire pll_all_locked_s;
wire ioctl_download_s;

synch_3 u_sync_osd   (osnotify_inmenu, osnotify_inmenu_s, clk_sys);
synch_3 u_sync_rst   (reset_n,         reset_n_s,         clk_sys);
synch_3 u_sync_lock  (pll_all_locked,  pll_all_locked_s,  clk_sys);
synch_3 u_sync_dl    (ioctl_download,  ioctl_download_s,  clk_sys);

///////////////////////////////////////////////////
// ROM Loader & Address Demux
///////////////////////////////////////////////////
//
// Single packed Pocket ROM (junofrst.rom, 106,496 bytes = 0x1A000):
//   0x00000 - 0x17FFF (96 KB) -> ioctl_index 0 (Program, Banked, Blitter ROMs)
//   0x18000 - 0x18FFF ( 4 KB) -> ioctl_index 1 (Z80 Sound ROM)
//   0x19000 - 0x19FFF ( 4 KB) -> ioctl_index 2 (i8039 MCU ROM)

reg         ioctl_download = 1'b0;
wire        ioctl_wr;
wire [24:0] ioctl_addr;
wire  [7:0] ioctl_dout;

always @(posedge clk_74a) begin
    if (dataslot_requestwrite)     ioctl_download <= 1'b1;
    else if (dataslot_allcomplete) ioctl_download <= 1'b0;
end

data_loader #(
    .ADDRESS_MASK_UPPER_4 (4'h0),
    .ADDRESS_SIZE         (25)
) rom_loader (
    .clk_74a              (clk_74a),
    .clk_memory           (clk_sys),

    .bridge_wr            (bridge_wr),
    .bridge_endian_little (bridge_endian_little),
    .bridge_addr          (bridge_addr),
    .bridge_wr_data       (bridge_wr_data),

    .write_en             (ioctl_wr),
    .write_addr           (ioctl_addr),
    .write_data           (ioctl_dout)
);

// Keep reset asserted briefly after dataslot_allcomplete so the last few bytes
// drain out of data_loader's dcfifo into BRAM before CPUs start executing.
reg [5:0] dl_drain_cnt = 6'd0;
always @(posedge clk_sys) begin
    if (ioctl_download_s || ioctl_wr) begin
        dl_drain_cnt <= 6'h3F;
    end else if (dl_drain_cnt != 6'd0) begin
        dl_drain_cnt <= dl_drain_cnt - 6'd1;
    end
end
wire rom_busy = ioctl_download_s || (dl_drain_cnt != 6'd0);

reg  [7:0] jf_ioctl_index;
reg [24:0] jf_ioctl_addr;
wire       jf_ioctl_wr = ioctl_wr && (ioctl_addr < 25'h1A000);

always @(*) begin
    if (ioctl_addr < 25'h18000) begin
        jf_ioctl_index = 8'd0;
        jf_ioctl_addr  = ioctl_addr;
    end else if (ioctl_addr < 25'h19000) begin
        jf_ioctl_index = 8'd1;
        jf_ioctl_addr  = ioctl_addr - 25'h18000;
    end else begin
        jf_ioctl_index = 8'd2;
        jf_ioctl_addr  = ioctl_addr - 25'h19000;
    end
end

///////////////////////////////////////////////////
// Interact Menu DIP Switches & Core Controls
///////////////////////////////////////////////////
//
// Hardware DIP switch definitions (MAME junofrst.cpp):
//   DSW1 (dip_sw[7:0]):
//     [3:0] Coinage A: 4'hF = 1c/1cr (default), 4'h0 = Free Play, etc.
//     [7:4] Coinage B: 4'hF = 1c/1cr (default)
//   DSW2 (dip_sw[15:8]):
//     [1:0] Lives:       2'b11 = 3 (default), 2'b10 = 4, 2'b01 = 5, 2'b00 = 256 (Cheat)
//     [2]   Cabinet:     1'b0 = Upright (default), 1'b1 = Cocktail
//     [3]   Unused:      1'b0
//     [6:4] Difficulty:  3'b111 = 1 Easiest (default) .. 3'b000 = 8 Hardest
//     [7]   Demo Sounds: 1'b0 = On (default), 1'b1 = Off
//   Default combined dip_sw = {8'h73, 8'hFF}

reg [1:0] cs_lives       = 2'b11;  // 3 lives
reg [2:0] cs_difficulty  = 3'b111; // 1 (Easiest)
reg       cs_cabinet     = 1'b0;   // Upright
reg       cs_demo_sounds = 1'b1;   // On (inverted into DSW2[7])
reg [3:0] cs_coinage     = 4'hF;   // 1 Coin / 1 Credit
reg       cs_flip_screen = 1'b0;   // Normal orientation
reg       cs_service     = 1'b0;   // Service switch off
reg       cs_reset_tog   = 1'b0;   // Toggles on Reset Core action

always @(posedge clk_74a) begin
    if (bridge_wr) begin
        case (bridge_addr)
            32'h10000000: cs_lives       <= bridge_wr_data[1:0];
            32'h10000004: cs_difficulty  <= bridge_wr_data[2:0];
            32'h10000008: cs_cabinet     <= bridge_wr_data[0];
            32'h1000000C: cs_demo_sounds <= bridge_wr_data[0];
            32'h10000010: cs_coinage     <= bridge_wr_data[3:0];
            32'h10000014: cs_flip_screen <= bridge_wr_data[0];
            32'h10000018: cs_service     <= bridge_wr_data[0];
            32'h1000001C: cs_reset_tog   <= ~cs_reset_tog;
            default: ;
        endcase
    end
end

// Synchronize interact settings into clk_sys domain
wire [12:0] interact_bus_74a = {
    cs_service,
    cs_flip_screen,
    cs_coinage,
    cs_demo_sounds,
    cs_cabinet,
    cs_difficulty,
    cs_lives
};
wire [12:0] interact_bus_s;

synch_3 #(.WIDTH(13)) u_sync_interact (
    .i   (interact_bus_74a),
    .o   (interact_bus_s),
    .clk (clk_sys)
);

wire [1:0] cs_lives_s       = interact_bus_s[1:0];
wire [2:0] cs_difficulty_s  = interact_bus_s[4:2];
wire       cs_cabinet_s     = interact_bus_s[5];
wire       cs_demo_sounds_s = interact_bus_s[6];
wire [3:0] cs_coinage_s     = interact_bus_s[10:7];
wire       cs_flip_screen_s = interact_bus_s[11];
wire       cs_service_s     = interact_bus_s[12];
// Note: cs_reset_tog synchronized separately so reset edge detection is clean
wire       cs_reset_tog_s;
synch_3 u_sync_reset_tog (cs_reset_tog, cs_reset_tog_s, clk_sys);

wire [7:0] dsw1 = {4'hF, cs_coinage_s};
wire [7:0] dsw2 = {~cs_demo_sounds_s, cs_difficulty_s, 1'b0, cs_cabinet_s, cs_lives_s};
wire [15:0] dip_sw = {dsw2, dsw1};

// Manual reset pulse generator (~85 ms at 49.152 MHz)
reg        last_reset_tog = 1'b0;
reg        manual_reset   = 1'b0;
reg [21:0] reset_count    = 22'd0;

always @(posedge clk_sys) begin
    last_reset_tog <= cs_reset_tog_s;
    if (!manual_reset && (cs_reset_tog_s != last_reset_tog)) begin
        manual_reset <= 1'b1;
        reset_count  <= 22'd1;
    end else if (manual_reset) begin
        if (reset_count == 22'h3FFFFF) begin
            manual_reset <= 1'b0;
            reset_count  <= 22'd0;
        end else begin
            reset_count <= reset_count + 22'd1;
        end
    end
end

///////////////////////////////////////////////////
// Video Output (256x224 vertical @ 6.144 MHz pixel clock)
///////////////////////////////////////////////////

wire       hblank_core, vblank_core;
wire       hs_core_n, vs_core_n;
wire       ce_pix;
wire [4:0] r_core, g_core, b_core;

// Accurate weighted resistor DAC conversion matching original Juno First PCB
// (credit: Paulb-nl; max sum 0x19+0x24+0x35+0x40+0x4D = 0xFF)
wire [7:0] r_8 = (r_core[0] ? 8'h19 : 8'h00) +
                 (r_core[1] ? 8'h24 : 8'h00) +
                 (r_core[2] ? 8'h35 : 8'h00) +
                 (r_core[3] ? 8'h40 : 8'h00) +
                 (r_core[4] ? 8'h4D : 8'h00);

wire [7:0] g_8 = (g_core[0] ? 8'h19 : 8'h00) +
                 (g_core[1] ? 8'h24 : 8'h00) +
                 (g_core[2] ? 8'h35 : 8'h00) +
                 (g_core[3] ? 8'h40 : 8'h00) +
                 (g_core[4] ? 8'h4D : 8'h00);

wire [7:0] b_8 = (b_core[0] ? 8'h19 : 8'h00) +
                 (b_core[1] ? 8'h24 : 8'h00) +
                 (b_core[2] ? 8'h35 : 8'h00) +
                 (b_core[3] ? 8'h40 : 8'h00) +
                 (b_core[4] ? 8'h4D : 8'h00);

reg        video_de_reg  = 1'b0;
reg        video_hs_reg  = 1'b0;
reg        video_vs_reg  = 1'b0;
reg [23:0] video_rgb_reg = 24'd0;
reg        hs_prev       = 1'b0;
reg        vs_prev       = 1'b0;

assign video_rgb_clock    = clk_core_6_144;
assign video_rgb_clock_90 = clk_core_6_144_90deg;
assign video_de           = video_de_reg;
assign video_hs           = video_hs_reg;
assign video_vs           = video_vs_reg;
assign video_rgb          = video_rgb_reg;
assign video_skip         = 1'b0;

always @(posedge clk_core_6_144) begin
    video_de_reg  <= 1'b0;
    video_rgb_reg <= 24'd0;

    if (~(vblank_core || hblank_core)) begin
        video_de_reg  <= 1'b1;
        video_rgb_reg <= {r_8, g_8, b_8};
    end

    // Pocket scaler expects 1-cycle active-high rising-edge pulses on HSync/VSync
    video_hs_reg <= ~hs_prev && ~hs_core_n;
    video_vs_reg <= ~vs_prev && ~vs_core_n;
    hs_prev      <= ~hs_core_n;
    vs_prev      <= ~vs_core_n;
end

///////////////////////////////////////////////////
// Audio Output (I2S 48 kHz, dual-mono from signed 16-bit mix)
///////////////////////////////////////////////////

wire signed [15:0] audio_mono;

sound_i2s #(
    .CHANNEL_WIDTH (16),
    .SIGNED_INPUT  (1)
) u_sound_i2s (
    .clk_74a    (clk_74a),
    .clk_audio  (clk_sys),

    .audio_l    (audio_mono),
    .audio_r    (audio_mono),

    .audio_mclk (audio_mclk),
    .audio_lrck (audio_lrck),
    .audio_dac  (audio_dac)
);

///////////////////////////////////////////////////
// Controls (Synchronized to clk_sys)
///////////////////////////////////////////////////

wire [15:0] joy1;
wire [15:0] joy2;

synch_3 #(.WIDTH(16)) u_sync_cont1 (
    .i   (cont1_key),
    .o   (joy1),
    .clk (clk_sys)
);

synch_3 #(.WIDTH(16)) u_sync_cont2 (
    .i   (cont2_key),
    .o   (joy2),
    .clk (clk_sys)
);

// Player 1
wire m_up1    = joy1[0];
wire m_down1  = joy1[1];
wire m_left1  = joy1[2];
wire m_right1 = joy1[3];
wire m_fire1  = joy1[4] | joy1[7]; // A or Y
wire m_warp1  = joy1[5] | joy1[6]; // B or X

// Player 2 (Dock P2 controller)
wire m_up2    = joy2[0];
wire m_down2  = joy2[1];
wire m_left2  = joy2[2];
wire m_right2 = joy2[3];
wire m_fire2  = joy2[4] | joy2[7];
wire m_warp2  = joy2[5] | joy2[6];

// Coin / Start
wire m_coin1  = joy1[14];           // Select
wire m_coin2  = joy2[14];           // P2 Select
wire m_start1 = joy1[15];           // Start
wire m_start2 = joy2[15] | joy1[9]; // P2 Start or P1 R1 shoulder

///////////////////////////////////////////////////
// Juno First Core Instance
///////////////////////////////////////////////////

wire pause_cpu = osnotify_inmenu_s;

// Active-low reset into JunoFirst: holds CPUs and sound hardware in reset until
// APF releases reset_n, both PLLs lock, ROM download finishes, and manual reset clears.
wire core_reset_n = reset_n_s & pll_all_locked_s & ~rom_busy & ~manual_reset;

JunoFirst u_junofirst (
    .reset          (core_reset_n),
    .clk_49m        (clk_sys),
    .clk_8m         (clk_8m),

    .coin           ({~m_coin2, ~m_coin1}),
    .start_buttons  ({~m_start2, ~m_start1}),
    .p1_joystick    ({~m_right1, ~m_left1, ~m_down1, ~m_up1}),
    .p2_joystick    ({~m_right2, ~m_left2, ~m_down2, ~m_up2}),
    .p1_fire        (~m_fire1),
    .p2_fire        (~m_fire2),
    .p1_warp        (~m_warp1),
    .p2_warp        (~m_warp2),
    .btn_service    (~cs_service_s),
    .dip_sw         (dip_sw),

    .video_hsync    (hs_core_n),
    .video_vsync    (vs_core_n),
    .video_csync    (),
    .video_hblank   (hblank_core),
    .video_vblank   (vblank_core),
    .ce_pix         (ce_pix),
    .video_r        (r_core),
    .video_g        (g_core),
    .video_b        (b_core),

    .sound          (audio_mono),
    .debug_p1       (),

    .h_center       (4'd0),
    .v_center       (4'd0),

    .ioctl_addr     (jf_ioctl_addr),
    .ioctl_data     (ioctl_dout),
    .ioctl_wr       (jf_ioctl_wr),
    .ioctl_index    (jf_ioctl_index),

    .pause          (pause_cpu),
    .underclock     (1'b0),
    .flip_vertical  (cs_flip_screen_s),

    .hs_address     (16'd0),
    .hs_data_in     (8'd0),
    .hs_data_out    (),
    .hs_write       (1'b0)
);

///////////////////////////////////////////////////
// Clocks (Main/Video PLL + 8 MHz Sound MCU PLL)
///////////////////////////////////////////////////

wire clk_core_6_144;
wire clk_core_6_144_90deg;
wire clk_sys;
wire pll_core_locked;

mf_pllbase mp1 (
    .refclk   (clk_74a),
    .rst      (1'b0),

    .outclk_0 (clk_core_6_144),
    .outclk_1 (clk_core_6_144_90deg),
    .outclk_2 (clk_sys),

    .locked   (pll_core_locked)
);

wire clk_8m;
wire pll_snd_locked;

mf_pllsound mp2 (
    .refclk   (clk_74a),
    .rst      (1'b0),

    .outclk_0 (clk_8m),

    .locked   (pll_snd_locked)
);

endmodule

`default_nettype wire
