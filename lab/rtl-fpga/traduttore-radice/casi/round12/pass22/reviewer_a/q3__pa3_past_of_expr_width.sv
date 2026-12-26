// pa3 past of expr width
module t(input clk, input [7:0] a, output logic [15:0] g, h); logic [7:0] q1; always_ff @(posedge clk) begin g <= $past(a + 8'd200); q1 <= a + 200; h <= q1; end endmodule
