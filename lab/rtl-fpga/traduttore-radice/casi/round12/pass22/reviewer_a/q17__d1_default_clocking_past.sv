// d1 default clocking past
module t(input clk, input [7:0] a, output logic [7:0] g, h); default clocking cb @(posedge clk); endclocking logic [7:0] r; always_ff @(posedge clk) begin g <= $past(a); r <= a; h <= r; end endmodule
