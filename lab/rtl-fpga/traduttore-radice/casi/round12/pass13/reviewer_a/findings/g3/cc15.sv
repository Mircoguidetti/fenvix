module cc15(input clk, input [7:0] a, output logic [7:0] q);
 wire [7:0] w; buf (w[0], 1'b0); pullup(w[1]); assign w[7:1] = a; and (w[0], a[0], a[1]); always_ff @(posedge clk) q <= w;
endmodule
