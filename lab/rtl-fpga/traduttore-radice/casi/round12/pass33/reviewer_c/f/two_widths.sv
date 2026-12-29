module sb #(parameter W = 8)(input [15:0] a, output [15:0] y, output [15:0] l);
  localparam logic signed [3:0] K = -3;
  function automatic logic [15:0] f(input logic [15:0] p); return p + W'(K >>> 1); endfunction   // -3 >>> 1 is -2
  localparam logic [15:0] L = f(16'd1);
  assign y = f(a), l = L;
endmodule
module t(input clk, input [15:0] a, output [15:0] y16, l16, y8, l8);
  sb #(16) u16(a, y16, l16);
  sb #(8) u8(a, y8, l8);
endmodule
