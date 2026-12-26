// {1'b0, a} > 9'd255
module t(input clk, input [7:0] a, b, d, input sel, output logic [7:0] y);
  localparam c0 = 1'b0; wire [0:0] w = {1'b0, a} > 9'd255;
  always @(w) y = d ^ 8'h5a;
endmodule
