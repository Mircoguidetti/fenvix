module bito #(N=64, W=16) (input clk, input [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
 localparam L=$clog2(N); logic [N-1:0][W-1:0] s [L*(L+1)/2+1]; assign s[0] = d;
 for (genvar i=0;i<L;i++) begin : g for (genvar j=0;j<=i;j++) begin : h localparam S = i*(i+1)/2+j, D = 1 << (i-j); always_ff @(posedge clk) for (int k=0;k<N;k++) if (!(k & D)) begin automatic bit up = !((k >> (i+1)) & 1); automatic bit gt = $signed(s[S][k]) > $signed(s[S][k|D]); s[S+1][k] <= gt == up ? s[S][k|D] : s[S][k]; s[S+1][k|D] <= gt == up ? s[S][k] : s[S][k|D]; end end end
 assign q = s[L*(L+1)/2];
endmodule
