//C clk=2@0,en=2@0
module case_336001182(input clk, input en, input f, input [7:0] a, output logic [7:0] o, output [7:0] y);
logic v0; logic [7:0] q, n;
always_ff @(posedge en) v0 <= ~v0;
logic l0;
always_latch if (!en) l0 = en;
wire w0 = ~l0;
logic l1 = 0;
always_latch if (clk) l1 = 1;
wire w1 = ~l1;
always_ff @(negedge v0) o <= q;
always_ff @(posedge v0 or posedge w1) begin if (v0) q <= q + 1; n <= n + q; end
assign y = q;
endmodule
