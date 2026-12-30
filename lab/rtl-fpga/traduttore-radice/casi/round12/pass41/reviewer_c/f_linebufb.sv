module linebufb(input clk, rst_n, input [1:0] mode, input en, input [7:0] d [4], output logic [7:0] q [4], output logic [15:0] s);
logic [7:0] w [4][4], nx [4][4];
always_comb begin nx = w; for (int y=0;y<4;y++) for (int x=0;x<4;x++) begin if (en) case (mode) 2'd0: nx[y][x] = x==0 ? d[y] : w[y][x-1]; 2'd1: nx[y][x] = y==0 ? d[x] : w[y-1][x]; 2'd2: if (x==y) nx[y][x] = 8'd1; else nx[y][x] = 0; default: ; endcase if (nx[y][x] == 8'hff) nx[y][x] = 0; end end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) w <= '{default:0}; else w <= nx;
always_comb begin s=0; for (int i=0;i<4;i++) begin q[i]=w[i][4-1]; s+=w[i][i]; end end
endmodule
