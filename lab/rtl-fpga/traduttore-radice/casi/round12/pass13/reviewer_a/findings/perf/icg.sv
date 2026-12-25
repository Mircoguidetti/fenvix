// a register file of 64 registers, each with its own clock gate; the address to write is the result of an adder made of full adders
module icg_cell(input clk, en, output gclk); reg l; always_latch if (!clk) l = en; assign gclk = clk & l; endmodule
module icg_fa(input a, b, ci, output s, co); wire x = a ^ b; wire g = a & b; wire p = x & ci; assign s = x ^ ci; assign co = g | p; endmodule
module icg_reg(input clk, en, input [31:0] d, output reg [31:0] q); wire g; icg_cell c(clk, en, g); always @(posedge g) q <= d; endmodule
module icg(input clk, we, input [31:0] base, offset, d, input [5:0] ra, output [31:0] rd);
  reg [31:0] b, o; reg w; always @(posedge clk) begin b <= base; o <= offset; w <= we; end
  wire [32:0] c; wire [31:0] s; assign c[0] = 1'b0;
  genvar i; generate for (i = 0; i < 32; i = i + 1) begin : add icg_fa f(b[i], o[i], c[i], s[i], c[i+1]); end endgenerate
  wire hit = s[31:8] == 0; wire [31:0] q [0:63];
  generate for (i = 0; i < 64; i = i + 1) begin : r icg_reg u(clk, w & hit & (s[7:2] == i), d, q[i]); end endgenerate
  assign rd = q[ra];
endmodule
