module f01u #(parameter N = 4)(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] m [N];
 always_ff @(posedge clk) begin for (int k = 0; k < N; k++) m[k] <= k == 0 ? a : m[k-1] + 8'(k); y <= m[N-1]; end
endmodule
module f01(input clk, input [7:0] a, output [7:0] y, z);
 f01u #(4) one(.clk(clk), .a(a), .y(y)); f01u #(300) two(.clk(clk), .a(a), .y(z));
endmodule
