module bank #(parameter A = 4, D = 8, parameter [D-1:0] INIT = 0)(input clk, input we, input [A-1:0] a, input [D-1:0] d, output reg [D-1:0] q); reg [D-1:0] m [(1<<A)-1:0]; integer i; initial for (i = 0; i < (1 << A); i = i + 1) m[i] = INIT + i; always @(posedge clk) begin if (we) m[a] <= d; q <= we ? d : m[a]; end endmodule
module t(input clk, input [3:0] we, input [5:0] a, input [31:0] d, output [31:0] q, output reg [1:0] s, output [7:0] z);
  wire [31:0] bq [3:0]; genvar i, j; generate for (i = 0; i < 4; i = i + 1) begin : r for (j = 0; j < 4; j = j + 1) begin : c bank #(.INIT(8'(16*i + j))) b(clk, we[j] & (a[5:4] == i), a[3:0], d[8*j +: 8], bq[i][8*j +: 8]); end end endgenerate
  always @(posedge clk) s <= a[5:4]; assign q = bq[s]; assign z = r[2].c[1].b.q ^ r[3].c[0].b.m[a[3:0]];
endmodule
