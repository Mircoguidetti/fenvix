module t_pastst(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) begin : b logic [7:0] x; x = a ^ 8'h0f; o <= $past(x); end endmodule
