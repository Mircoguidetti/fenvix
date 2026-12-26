//C clk=2
module q11(input clk, input rst, input signed [3:0] i, input [7:0] a, output logic [15:0] v);
 always_ff @(posedge clk) if (i < 0) v[i + 8] <= a[0]; always_ff @(negedge clk) if (i >= 0) v[i + 8] <= a[1];
endmodule
