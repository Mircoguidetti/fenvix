//C clk=4@1,en=4@1
module case_336000580(input clk, input en, input f, input [7:0] a, output logic [7:0] o, output [7:0] y);
logic v0 = 1; logic [7:0] q, n;
always_ff @(posedge clk) v0 <= a[1];
logic l0 = 1;
always_latch if (en) l0 = !en;
logic l1;
always_latch if (en) l1 = ~v0;
logic l2 = 0;
always_latch if (en & f) l2 = v0;
always_ff @(negedge v0) o <= a;
always_ff @(posedge l0) begin if (clk) q <= q + 1; n <= n + 1; end
assign y = n;
endmodule
