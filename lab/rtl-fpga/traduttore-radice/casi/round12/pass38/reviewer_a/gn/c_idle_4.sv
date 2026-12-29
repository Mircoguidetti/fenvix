//C clk=4@0,en=6@1
module c_idle_4(input clk, input en, input f, input [7:0] a, output logic [7:0] o, output [7:0] y);
logic v0 = 1; logic [7:0] q, n;
always_ff @(negedge en) v0 <= a[1];
logic l0 = 0;
always_latch if (en ^ clk) l0 = f;
wire w0 = (l0 & a[2]) | (~l0 & a[2]);
logic l1 = 1;
always_latch if (en | clk) l1 = !en;
wire w1 = l1 | clk;
logic l2 = 1;
always_latch if (en | clk) l2 = 1;
wire w2 = f | (l2 & f);
always_ff @(negedge w2 iff (l0 & clk)) o <= a;
always_ff @(posedge l1) begin if (w1) q <= q + 1; n <= n + q; end
assign y = q + w0;
endmodule
