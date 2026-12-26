module reg4(input clk, input rst_n, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk or negedge rst_n) if(!rst_n) q<=0; else q <= q ^ d; endmodule
module a7(input clk, input rst_n, input [3:0] x, output [7:0] y); logic [7:0] w = '1; reg4 u(.clk(clk), .rst_n, .d(x), .q(w[3:0])); reg4 v(.clk(clk), .rst_n, .d(~x), .q(w[7:4])); assign y = w; endmodule
