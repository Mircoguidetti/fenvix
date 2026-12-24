//C clk=2
module l_c(input clk, input we, input [3:0] a, input [3:0] ra, input [7:0] d, output reg [7:0] q); logic [7:0] m0 [0:7]; always_ff @(posedge clk iff we & ~a[3]) m0[a[2:0]] <= d; always_ff @(posedge clk iff we & a[3]) m0[a[2:0]] <= ~d; always_ff @(posedge clk) q <= m0[ra[2:0]]; endmodule
