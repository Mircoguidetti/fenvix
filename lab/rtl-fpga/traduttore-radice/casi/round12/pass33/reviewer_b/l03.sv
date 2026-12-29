module icg(input logic clk_i, en_i, test_en_i, output logic clk_o); logic clk_en; always_latch begin if (clk_i == 1'b0) clk_en <= en_i | test_en_i; end assign clk_o = clk_i & clk_en; endmodule
module rf #(parameter N = 4)(input clk, we, input [1:0] wa, ra, input [7:0] wd, output [7:0] rd); logic [N-1:0] ck; logic [7:0] wq; logic [7:0] m [N]; always_ff @(posedge clk) wq <= wd;
 for (genvar i = 0; i < N; i++) begin : g icg u(.clk_i(clk), .en_i(we && wa == i), .test_en_i(1'b0), .clk_o(ck[i])); always_latch if (ck[i]) m[i] = wq; end assign rd = m[ra]; endmodule
module t(input clk, we, input [1:0] wa, ra, input [7:0] wd, output [7:0] rd, output logic [15:0] c, output hit); rf u(.*); always_ff @(posedge clk) c <= c + rd; assign hit = c == 16'h1234; endmodule
