module p9(input [15:0] a, output logic [15:0] y);
 localparam logic [8:1] M = 8'b1000_0001; function automatic int cnt(input int n); cnt = 0; for (int g = 0; g < n; g++) if (M[g]) cnt++; else cnt += 16; endfunction localparam int Q = cnt(9); assign y = Q;
endmodule
