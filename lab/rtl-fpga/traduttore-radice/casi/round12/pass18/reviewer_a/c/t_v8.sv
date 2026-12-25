module t_v8(input clk, input [2:0] i, input [3:0] a, output reg [0:15] y, output reg [19:4] h);
  always @(posedge clk) begin y[i +: 4] <= a; y[i+8 -: 4] <= ~a; h[i+8 -: 4] <= a; y[14:15] <= a; end
endmodule
