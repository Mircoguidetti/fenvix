module n8 #(parameter N = 16) (input logic clk, rst_n, en, input logic [N-1:0][7:0] a, w, output logic [N-1:0][31:0] o);
logic [N-1:0][N-1:0][31:0] s;
always_ff @(posedge clk or negedge rst_n) for (int r=0;r<N;r++) for (int c=0;c<N;c++) if (!rst_n) s[r][c] <= 0; else if (en) s[r][c] <= (r==0 ? 32'd0 : s[r-1][c]) + 32'(a[r]*w[c]);
assign o = s[N-1];
endmodule
