module s(input clk, input [3:0] d, input en, output logic [3:0] q); always_ff @(posedge clk) if (en) q <= d; endmodule
module t(input clk, input [15:0] d, input [3:0] e, output [15:0] q); s u[3:0](.clk(clk), .d(d), .en(e), .q(q)); endmodule
