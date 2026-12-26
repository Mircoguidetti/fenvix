module iff4(input clk, input en, input rst, input [7:0] a, output logic [7:0] q);
logic l; always_latch if (!en) l = a[0];
always_ff @(posedge clk iff l or posedge rst) if (rst) q <= 0; else q <= q + a;
endmodule
