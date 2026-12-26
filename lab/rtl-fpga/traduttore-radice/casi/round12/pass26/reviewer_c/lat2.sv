module lat2(input clk, input en, input rst, input [7:0] a, output logic [7:0] q);
logic l; always_latch if (en) l = rst;
always_ff @(posedge clk or posedge l) if (l) q <= 8'h55; else q <= q + a;
endmodule
