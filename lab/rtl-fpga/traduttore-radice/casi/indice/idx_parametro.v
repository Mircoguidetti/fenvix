module idx_parametro(input clk, input [2:0] s2, output reg y);
  localparam signed [25:0] p3 = 631226504;
  wire signed [31:0] y0;
  assign y0 = p3[29 + s2 -: 1];
  always @(posedge clk) y <= y0[0];
endmodule
