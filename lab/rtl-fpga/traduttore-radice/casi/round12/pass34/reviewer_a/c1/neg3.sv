module t(input clk, input signed [3:0] a, b, input d, output logic [7:-8] y);
 always_ff @(posedge clk) y[a+b] <= d;
endmodule
