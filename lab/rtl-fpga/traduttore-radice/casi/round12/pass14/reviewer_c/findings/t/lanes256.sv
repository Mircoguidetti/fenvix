module t(input clk, rst, input [255:0] we, input [4:0] wa, ra, input [31:0] d, output [2047:0] o);
 for (genvar i = 0; i < 256; i++) begin : lane   // 256 lanes, each one with a small register file of 32 x 8 and a reset
  logic [7:0] rf [32];
  always_ff @(posedge clk)
   if (rst) for (int k = 0; k < 32; k++) rf[k] <= 0;
   else if (we[i]) rf[wa] <= d[7:0];
  assign o[8*i +: 8] = rf[ra];
 end
endmodule
