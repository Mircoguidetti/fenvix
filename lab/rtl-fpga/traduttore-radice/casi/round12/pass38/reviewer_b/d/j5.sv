module j5(input clk, input signed [15:0] pos, r, input [7:-8] tap, output logic o);
 wire signed [15:0] k = pos - r;
 always_ff @(posedge clk) o <= (k >= -8 && k <= 7) ? tap[k] : 1'b0;
endmodule
