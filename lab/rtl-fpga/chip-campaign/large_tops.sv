// Tops for the designs whose own top has SystemVerilog interfaces as ports: sv2v and Yosys need plain ports, and an interface left inside would lose its logic.
`ifdef TOP_NYUZI
`include "defines.svh"
import defines::*;
module nyuzi_top (
    input clk, reset, input [15:0] interrupt_req,
    input s_awready, s_wready, s_bvalid, s_arready, s_rvalid, input [`AXI_DATA_WIDTH-1:0] s_rdata,
    output [AXI_ADDR_WIDTH-1:0] m_awaddr, m_araddr, output [7:0] m_awlen, m_arlen, output [2:0] m_awprot, m_arprot,
    output m_awvalid, m_wlast, m_wvalid, m_bready, m_arvalid, m_rready, m_aclk, m_aresetn, output [`AXI_DATA_WIDTH-1:0] m_wdata,
    input scalar_t read_data, output write_en, read_en, output scalar_t address, write_data,
    input tck, trst_n, tdi, tms, output tdo);
    axi4_interface axi(); io_bus_interface io(); jtag_interface jt();
    assign axi.s_awready = s_awready, axi.s_wready = s_wready, axi.s_bvalid = s_bvalid, axi.s_arready = s_arready, axi.s_rvalid = s_rvalid, axi.s_rdata = s_rdata;
    assign m_awaddr = axi.m_awaddr, m_araddr = axi.m_araddr, m_awlen = axi.m_awlen, m_arlen = axi.m_arlen, m_awprot = axi.m_awprot, m_arprot = axi.m_arprot;
    assign m_awvalid = axi.m_awvalid, m_wlast = axi.m_wlast, m_wvalid = axi.m_wvalid, m_bready = axi.m_bready, m_arvalid = axi.m_arvalid, m_rready = axi.m_rready;
    assign m_aclk = axi.m_aclk, m_aresetn = axi.m_aresetn, m_wdata = axi.m_wdata;
    assign io.read_data = read_data, write_en = io.write_en, read_en = io.read_en, address = io.address, write_data = io.write_data;
    assign jt.tck = tck, jt.trst_n = trst_n, jt.tdi = tdi, jt.tms = tms, tdo = jt.tdo;
    nyuzi u (.clk, .reset, .axi_bus(axi), .io_bus(io), .jtag(jt), .interrupt_req);
endmodule
`endif

`ifdef TOP_PULPISSIMO
// The clock generator belongs to the foundry and is not public: the reference clock goes straight through.
module gf22_FLL (
    output FLLCLK, input FLLOE, REFCLK, output LOCK, input CFGREQ, output CFGACK, input [1:0] CFGAD, input [31:0] CFGD, output [31:0] CFGQ,
    input CFGWEB, RSTB, PWD, RET, TM, TE, TD, output TQ, input JTD, output JTQ);
    assign FLLCLK = REFCLK, LOCK = 1'b1, CFGACK = CFGREQ, CFGQ = 32'd0, TQ = 1'b0, JTQ = 1'b0;
endmodule
// The pads belong to the foundry or to the FPGA maker: a plain three-state pin, without the pull-up and pull-down resistors.
module pad_functional_pu (input OEN, I, output O, input PEN, inout PAD); assign PAD = OEN ? 1'bz : I, O = PAD; endmodule
module pad_functional_pd (input OEN, I, output O, input PEN, inout PAD); assign PAD = OEN ? 1'bz : I, O = PAD; endmodule
`endif
