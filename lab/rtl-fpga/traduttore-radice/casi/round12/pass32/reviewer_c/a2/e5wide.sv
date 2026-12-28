module s(input clk, input rst, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) if (rst) q <= 0; else q <= q + d; endmodule
module t(input clk, input rst, input [7:0] d, output logic [7:0] o); reg [7:0] cnt; initial cnt = 8'd200; s u(.clk, .rst, .d, .q(cnt)); assign o = cnt; endmodule
