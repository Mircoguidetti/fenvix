module sub #(parameter W=4)(input clk, input [7:0] d, input [4:0] a, output logic [7:0] m[1<<W]); always_ff @(posedge clk) m[a] <= d; endmodule
module t(input clk, input [7:0] d, input [4:0] a, output logic [7:0] m[8], n[32]); sub #(3) u(clk,d,a,m); sub #(5) v(clk,d,a,n); endmodule
