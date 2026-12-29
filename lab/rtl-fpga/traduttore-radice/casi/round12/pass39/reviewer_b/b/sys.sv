module t #(parameter N=3, W=8)(input logic clk, rst_n, en, load, input logic signed [N-1:0][W-1:0] a, w, output logic signed [N-1:0][2*W+3:0] psum);
 logic signed [W-1:0] h [0:N-1][0:N]; logic signed [W-1:0] wt [0:N-1][0:N-1]; logic signed [2*W+3:0] v [0:N][0:N-1];
 for (genvar r=0;r<N;r++) begin : R
  assign h[r][0] = a[r];
  for (genvar c=0;c<N;c++) begin : C
   if (r==0) assign v[0][c] = '0;
   always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h[r][c+1] <= '0; v[r+1][c] <= '0; wt[r][c] <= '0; end
    else begin if (load) wt[r][c] <= (r==0) ? w[c] : wt[(r==0)?0:r-1][c]; if (en) begin h[r][c+1] <= h[r][c]; v[r+1][c] <= v[r][c] + h[r][c]*wt[r][c]; end end
  end
 end
 for (genvar c=0;c<N;c++) assign psum[c] = v[N][c];
endmodule
