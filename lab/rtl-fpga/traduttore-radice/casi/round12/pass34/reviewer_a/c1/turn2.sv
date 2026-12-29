module t(input clk, input [3:0] a, b, input [1:0] d, output logic [0:15][1:0] y, output logic [0:13][1:0] z, output logic [1:16][1:0] x);
 always_ff @(posedge clk) begin y[a-b] <= d; z[~a] <= d; x[a*b] <= d; end
endmodule
