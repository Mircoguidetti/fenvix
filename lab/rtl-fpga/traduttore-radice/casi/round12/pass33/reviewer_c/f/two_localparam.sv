module sb #(parameter X = 8)(input [15:0] a, output [15:0] y);
  localparam logic signed [3:0] K = -3;
  localparam logic [15:0] L = 16'd1 + X'(K >>> 1);   // -3 >>> 1 is -2: with X = 8 it is 16'h00ff
  assign y = a ^ L;
endmodule
module t(input clk, input [15:0] a, output [15:0] y8, y16);
  sb #(8) u8(a, y8);
  sb #(16) u16(a, y16);
endmodule
