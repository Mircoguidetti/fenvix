package p; logic [7:0] v = 8'd4; endpackage
module s; initial p::v = 9; endmodule
module t(input clk, input [7:0] a, output logic [7:0] y); s u(); logic [7:0] r = p::v; always_ff @(posedge clk) begin r <= r + a; y <= r ^ p::v; end endmodule
