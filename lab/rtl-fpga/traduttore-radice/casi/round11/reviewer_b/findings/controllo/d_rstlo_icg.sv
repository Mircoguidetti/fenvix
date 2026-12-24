//C clk=2
module d_rstlo_icg(input clk, input rst_n, input en, input [7:0] d, output reg [7:0] q); reg l; always_latch if (!clk) l = en & rst_n; wire g = clk & l; always @(posedge g or negedge rst_n) if (!rst_n) q <= 8'hA5; else q <= q + d; endmodule
