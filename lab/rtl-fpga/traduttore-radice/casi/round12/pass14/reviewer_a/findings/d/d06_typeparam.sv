module s #(type T=logic [3:0], int N=2)(input clk, input T a, output T b); T r[N]; always_ff @(posedge clk) begin r[0] <= a; for (int i=1;i<N;i++) r[i] <= r[i-1]; end assign b = r[N-1]; endmodule
module t(input clk, input [7:0] d, output [7:0] o, output signed [2:0] p); s #(logic [7:0],3) u(clk,d,o); s #(.T(logic signed [2:0]),.N(5)) v(clk,d[2:0],p); endmodule
