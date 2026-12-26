module stage #(parameter BYPASS = 0)(input clk, input [7:0] d, output logic [7:0] q);
  logic [7:0] r; always_ff @(posedge clk) r <= d;
  always_comb if (~BYPASS) q = r; else q = d;
endmodule
module t_en1 #(parameter logic BYPASS = 1'b1)(input clk, input [7:0] a, output [7:0] o); stage #(.BYPASS(BYPASS)) u(clk, a, o); endmodule
