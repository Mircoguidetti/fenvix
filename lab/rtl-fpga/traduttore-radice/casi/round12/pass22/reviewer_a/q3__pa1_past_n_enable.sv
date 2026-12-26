// pa1 past n enable
module t(input clk, input [7:0] a, output logic [7:0] g, h); logic [7:0] q1,q2; always_ff @(posedge clk) begin g <= $past(a,2); q1 <= a; q2 <= q1; h <= q2; end endmodule
