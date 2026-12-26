// t - clk=2
module t(input clk, input [1:0] a, input [7:0] d, input s, output logic [7:0] q, r); logic [7:0] m [3][4], n[4]; always_ff @(posedge clk) begin m[0]<='{d,m[0][0],m[0][1],m[0][2]}; for(int i=1;i<3;i++) m[i]<=m[i-1]; n<= s?m[2]:m[1]; end assign q=n[a], r=m[2][a^d[1:0]]; endmodule
