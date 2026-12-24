module k19_priority_if(input clk, input [2:0] s, input [3:0] a, output reg [3:0] q); always @(posedge clk) priority if (s[0]) q <= a; else if (s[1]) q <= ~a; else if (s == 4) q <= 0; endmodule
