module m1(input clk, input [2:0] i, input [1:0] j, output logic signed [31:0] y);
 logic signed [31:0] n, d;
 always_comb begin
  case (i) 0: n = 32'sh80000000; 1: n = 7; 2: n = -100; 3: n = 32'sh7fffffff; 4: n = 1; 5: n = 0; 6: n = 12345; default: n = -1; endcase
  case (j) 0: d = -1; 1: d = 3; 2: d = -7; default: d = 1; endcase
  y = n / d;
 end
endmodule
