module a3(input clk, input ld, input [7:0] d, input [2:0] a, input [2:0] b, output reg [7:0] y [0:7]);
  always @(posedge clk) begin y[a] <= y[b]; y[b][3:0] <= y[a][7:4]; if (ld) y[3] <= d; y[b][a] <= y[a][b]; end
endmodule
