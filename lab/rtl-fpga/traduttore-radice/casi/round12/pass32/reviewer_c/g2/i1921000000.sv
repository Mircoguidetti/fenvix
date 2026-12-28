module s0(input clk, input en, input logic [7:0] e, output logic [7:0] q); assign q = e; endmodule
module t(input clk, input clk2, input en, input [7:0] a, output [31:0] o); logic [7:0] r0;
initial r0 <= 8'd22;
always_ff @(negedge clk) r0 <= ~r0;
logic [7:0] r1 = 8'd98;
initial r1 = 8'd193;
always_ff @(posedge clk) r1 <= a;
logic [7:0] r2;
initial r2 <= 8'd150;
always_ff @(posedge clk) if (en) r2 <= ~r2;
logic [7:0] w0;
s0 u0(.clk(clk), .en(en), .e(r1), .q(w0));
assign o = {r0, r1, r2, w0}; endmodule
