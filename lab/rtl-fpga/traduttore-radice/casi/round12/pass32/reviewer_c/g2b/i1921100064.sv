module s0(input clk, input en, input logic [0:0] e = 1'd1, output logic [0:0] q); always_ff @(posedge clk) q <= e; endmodule
module t(input clk, input clk2, input en, input [0:0] a, output [4:0] o); logic [0:0] r0 = 1'd1;
always_ff @(posedge clk) r0 <= a;
logic [0:0] r1 = 1'd1;
always_ff @(posedge clk2) if (en) r1 <= a;
logic [0:0] r2 = 1'd1 ^ 1'(0);
always_ff @(posedge clk) r2 <= r2 + 1;
logic [0:0] w0;
s0 u0(.clk(clk), .en(en), .e(a), .q(w0));
logic [0:0] z0; always_latch if (en) z0 = r1;
assign o = {r0, r1, r2, w0, z0}; endmodule
