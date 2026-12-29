module t(input clk, input [3:0] a, b, input d, output logic [0:15] y, output logic [0:13] z, output logic [1:16] x);
 always_ff @(posedge clk) begin y[a+b] <= d; z[a+b] <= d; x[a+b] <= d; end
endmodule
