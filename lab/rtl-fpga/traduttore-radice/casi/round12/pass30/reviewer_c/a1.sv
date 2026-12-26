module a1(output [15:0] y0, y1, y2, y3, y4, y5, y6);
 localparam logic [3:0] P = 4'b1x00, Q = 4'b0x00; localparam logic X = 1'bx;
 if (P[2] && (Q !== 4'd3)) assign y0 = 1; else assign y0 = 2;
 if (P inside {4'b1000}) assign y1 = 1; else assign y1 = 2;
 if (P ==? 4'b11??) assign y2 = 1; else assign y2 = 2;
 if (Q -> 0) assign y3 = 1; else assign y3 = 2;
 if (X <-> 1'b0) assign y4 = 1; else assign y4 = 2;
 function automatic int f(input logic k); return k ? 5 : 2; endfunction
 localparam int L = f(X); assign y5 = L;
 if (X & (P === 4'b1x00)) assign y6 = 1; else assign y6 = 2;
endmodule
