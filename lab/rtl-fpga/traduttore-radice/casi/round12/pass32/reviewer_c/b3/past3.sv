package p; logic [3:0] r = 4'd5; endpackage
module t(input clk, input [3:0] a, output logic [3:0] o); always_ff @(posedge clk) begin p::r <= a; o <= $past(p::r); end endmodule
