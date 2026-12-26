// t - clk=2
module t(input clk, input [1:0] a, input [7:0] d, input s, output logic [7:0] q, r); logic [7:0] m [2:3][4], n[4]; always_ff @(posedge clk) begin m[2][a]<=d; if(s) m[3]<=m[2]; n<=m[3]; end assign q=n[a], r=m[3][a^d[1:0]]; endmodule
