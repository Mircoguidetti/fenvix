module t(input clk, input signed [3:0] a, b, input [1:0] d, output logic [3:-4][1:0] y);
 always_ff @(posedge clk) y[a] <= d;
endmodule
