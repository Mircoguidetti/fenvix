//C clk=2
module d_rsthi_icg(input clk, input rst, input en, input [7:0] d, output reg [7:0] q); reg l; always_latch if (!clk) l = en & ~rst; wire g = clk & l; always @(posedge g or posedge rst) if (rst) q <= 8'hA5; else q <= q + d; endmodule
