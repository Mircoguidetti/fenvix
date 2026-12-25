module x_rr #(parameter W=2)(input clk, input [W-1:0] a, b, output logic [7:0] y); always_ff @(posedge clk) begin y = 0; repeat (a + b) y++; end endmodule
module x_s32(input [31:0] a, output [31:0] y); assign y = a; endmodule
module t_o3(input clk, input signed [3:0] a, output logic [7:0] y); function automatic logic k(input signed [3:0] x, output logic signed [3:0] o); o = x; return 1; endfunction logic t; always_comb t = k(a, y); endmodule
