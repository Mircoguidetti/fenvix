//C clk=2
module f_readmem(input clk, input [3:0] a, output reg [7:0] q); reg [7:0] m [0:15]; initial $readmemh("/tmp/rev_g11_b/work/x.hex", m); always @(posedge clk) q <= m[a]; endmodule
