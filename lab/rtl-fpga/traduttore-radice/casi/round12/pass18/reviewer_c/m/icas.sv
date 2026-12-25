module t(input clk, input [2:0] s, input [7:0] a, output reg y); always @* case (s) 0,1,2: y = a[s]; 3'd3: y = ^a; 4,5: y = a[7-s]; default y = 1; endcase endmodule
