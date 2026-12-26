// t - clk=2
module t(input clk, input [1:0] a, input [7:0] d, input w, output [7:0] q, r); reg [7:0] m [0:2][0:3], n [0:3]; always_ff @(posedge clk) begin m[a[0]][a]<=d; if(w) n<=m[3]; end assign q=n[a], r=m[2][a]; endmodule
