// PicoRV32 with a memory of 512 words of 32 bits that nothing fills: a bench writes the program in `ram` by name, with the reset active. A write at
// 0x10000000 goes to `out`. Needs picorv32.v.
module soc(input clk, input resetn, output trap, output reg [31:0] out, output reg out_valid);
  reg [31:0] ram [0:511]; reg [31:0] rdata; reg ready;
  wire valid, instr; wire [31:0] addr, wdata; wire [3:0] wstrb;
  wire use_ram = valid && !ready && addr[31:28] == 0;
  wire [31:0] old = ram[addr[10:2]];
  always @(posedge clk) begin
    ready <= resetn && valid && !ready; rdata <= old; out_valid <= 0;
    if (!resetn) out <= 0;
    else if (valid && !ready && addr[31:28] == 1 && wstrb != 0) begin out <= wdata; out_valid <= 1; end
    if (use_ram && wstrb != 0) ram[addr[10:2]] <= {wstrb[3] ? wdata[31:24] : old[31:24], wstrb[2] ? wdata[23:16] : old[23:16],
                                                    wstrb[1] ? wdata[15:8] : old[15:8], wstrb[0] ? wdata[7:0] : old[7:0]};
  end
  picorv32 #(.ENABLE_COUNTERS(0), .CATCH_MISALIGN(0), .CATCH_ILLINSN(1)) cpu(.clk(clk), .resetn(resetn), .trap(trap), .mem_valid(valid), .mem_instr(instr), .mem_ready(ready),
    .mem_addr(addr), .mem_wdata(wdata), .mem_wstrb(wstrb), .mem_rdata(rdata), .pcpi_wr(1'b0), .pcpi_rd(32'd0), .pcpi_wait(1'b0), .pcpi_ready(1'b0), .irq(32'd0));
endmodule
