module iff3(input clk, input en, input f, input [7:0] a, output logic [7:0] q);
logic l; always_latch if (en) l = f; logic [7:0] m[4];
always_ff @(posedge clk iff l) m[a[1:0]] <= m[a[3:2]] + a;
always_ff @(negedge clk) q <= m[a[1:0]];
endmodule
