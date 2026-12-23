module q(input clk, input rst, input we_i, input [4:0] waddr_i, input [31:0] wdata_i, input jwe, input [4:0] ja, input [31:0] jd,
  input [4:0] r1, output reg [31:0] d1, output reg [31:0] jo);
  reg [31:0] regs[0:31];
  always @(posedge clk) if (rst == 1'b1) begin
    if (we_i && waddr_i != 0) regs[waddr_i] <= wdata_i; else if (jwe && ja != 0) regs[ja] <= jd; end
  always @(*) if (r1 == 0) d1 = 0; else if (r1 == waddr_i && we_i) d1 = wdata_i; else d1 = regs[r1];
  always @(*) if (ja == 0) jo = 0; else jo = regs[ja];
endmodule
