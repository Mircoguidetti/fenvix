// pa4 past signed
module t(input clk, input signed [7:0] a, output logic [15:0] g, h); logic signed [7:0] q1; always_ff @(posedge clk) begin g <= $past(a); q1 <= a ; h <= q1; end endmodule
