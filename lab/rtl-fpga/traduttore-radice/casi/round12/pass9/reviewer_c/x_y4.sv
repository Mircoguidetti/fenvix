module ff(input clk, we, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) begin if (we) q <= a; if (we && a == 8'hff) $display("%m: full"); end endmodule
module y4(input clk, input [1:0] we, input [7:0] a, output [7:0] q, r); ff d(clk, we[0], a, q); ff e(clk, we[1], a, r); endmodule
