module n3(input clk, input signed [3:0] a, input [3:0] b, input d, output logic [15:0] o);
 always_ff @(posedge clk) o[a] <= d;
endmodule
