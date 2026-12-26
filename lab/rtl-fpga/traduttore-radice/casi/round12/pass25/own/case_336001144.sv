//C clk=4@0,en=6@1
module case_336001144(input clk, input en, input f, input [7:0] a, output logic [7:0] o, output [7:0] y);
logic v0 = 1; logic [7:0] q, n;
always_ff @(negedge clk) v0 <= ~v0;
logic l0 = 1;
always_latch if (!en) l0 = a[0];
logic l1;
always_latch if (en) l1 = !en;
wire w1 = l1 & l0;
always_ff @(posedge w1) o <= o + 1;
always_ff @(posedge w1) begin if (v0) q <= o; n <= n + a; end
assign y = q;
endmodule
