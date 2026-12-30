module var216(input clk,rst, input [15:0] v, input [15:0][9:0] x, input [15:0][15:0] d, input [9:0] r, output logic [15:0] y); logic [15:0] h[1024]; always_ff @(posedge clk) begin if (rst) for(int i=0;i<1024;i++) h[i]<=0; else for(int i=0;i<16;i++) if (v[i]) h[x[i]] <= d[i]; else if (d[i][0]) h[x[i]][3:0] <= 0; end assign y=h[r];
endmodule
