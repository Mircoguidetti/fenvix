//C clk=4@1,en=2@0
module d1(input clk, input en, input f, input [7:0] a, output logic [7:0] o, output [7:0] y);
logic v0 = 1; logic [7:0] q, n;
always_ff @(negedge en) v0 <= 1;
logic l0 = 1;
always_latch if (en ^ clk) l0 = f;
always_ff @(negedge clk) begin if (l0) q <= n; n <= n + 1; end
assign y = q ^ n;
endmodule
