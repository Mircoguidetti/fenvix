module a7b(input clk, input signed [3:0] m, input [3:0] d, output logic [16:1][3:0] q);
 initial q = 0; always_ff @(posedge clk) q[m] <= d;
endmodule
