module t(input clk, input [7:0] a, output logic [7:0] y1, y2, y3, y4, y5, y6);
  localparam logic [1:0] X = 2'b1x;
  localparam logic [7:0] C = 8'b1010_0101;
  localparam logic [3:0] Z = 4'bzz01;
  if (X === 2'b1x) assign y1 = a; else assign y1 = ~a;
  if ({2{X}} == 4'd3) assign y2 = a; else assign y2 = ~a;
  if (X[1] !== 1'b1) assign y3 = a; else assign y3 = ~a;
  if ($countones(C[9:2]) == 3) assign y4 = a; else assign y4 = ~a;
  if ($isunknown(Z)) assign y5 = a; else assign y5 = ~a;
  if ($onehot(X)) assign y6 = a; else assign y6 = ~a;
endmodule
