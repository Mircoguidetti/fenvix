// grid in one module: borders wired, inside registers, struct cells
module d04 #(parameter N=4,W=8)(input clk, rst_n, en, input [N-1:0] vi, input signed [W-1:0] a [N], w [N], output logic signed [2*W+3:0] y [N], output logic [N-1:0] vo, input ld);
 typedef struct packed {logic v; logic signed [W-1:0] d;} c_t; c_t h [N][N+1]; logic signed [2*W+3:0] p [N+1][N]; logic signed [W-1:0] wt [N+1][N]; logic [N:0][N-1:0] vv;
 for (genvar i=0;i<N;i++) begin assign h[i][0]='{v:vi[i],d:a[i]}; assign p[0][i]='0; assign wt[0][i]=w[i]; assign y[i]=p[N][i]; assign vo[i]=vv[N][i]; assign vv[0][i]=h[0][i].v; end
 for (genvar r=0;r<N;r++) for (genvar c=0;c<N;c++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h[r][c+1]<='0; p[r+1][c]<='0; wt[r+1][c]<='0; vv[r+1][c]<='0; end else begin if (en) begin h[r][c+1]<=h[r][c]; vv[r+1][c]<=vv[r][c]; if (h[r][c].v) p[r+1][c]<=p[r][c]+h[r][c].d*wt[r+1][c]; end if (ld) wt[r+1][c]<=wt[r][c]; end
endmodule
