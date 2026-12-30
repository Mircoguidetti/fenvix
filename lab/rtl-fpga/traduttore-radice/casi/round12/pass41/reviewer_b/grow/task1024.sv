module task1024(input clk, input [1023:0] m, input [7:0] a,b, input [15:0] r, output logic [7:0] y); logic [7:0] q[1024]; task automatic w(input int i, input logic [7:0] x); if (x[0]) q[i] <= x; else if (x[1]) begin if (m[i]) return; q[i][3:0] <= x[7:4]; end endtask always_ff @(posedge clk) for(int i=0;i<1024;i++) if(m[i]) w(i,a); else w(1023-i,b); assign y=q[r];
endmodule
