// top e2_trap
// top e2_tilt
// top e2_acc
// top e2_lfsr
// top e2_ptr
// top e2_ev
// skew/deskew triangular delays built from generate with different depth
module e2_dly #(parameter D=0,W=8)(input logic clk,en, input logic [W-1:0] i, output logic [W-1:0] o); if (D==0) assign o=i; else if (D==1) begin logic [W-1:0] r; always_ff @(posedge clk) if (en) r<=i; assign o=r; end else begin logic [D-1:0][W-1:0] r; always_ff @(posedge clk) if (en) r<={r[D-2:0],i}; assign o=r[D-1]; end endmodule
module e2_trap #(parameter N=5)(input logic clk,en, input logic [N-1:0][7:0] i, output logic [0:N-1][7:0] sk,ds); for (genvar k=0;k<N;k++) begin e2_dly #(.D(k)) s(.clk,.en,.i(i[k]),.o(sk[k])); e2_dly #(.D(N-1-k)) t(.clk,.en,.i(sk[k]),.o(ds[k])); end endmodule
module e2_tilt #(parameter N=4)(input logic clk, input logic [N-1:0][N-1:0][3:0] a, input logic tr, output logic [N-1:0][N-1:0][3:0] y, output logic [5:0] tc);
 logic [3:0] t [N][N]; always_comb begin tc='0; foreach (t[i,j]) begin t[i][j]= tr ? a[j][i] : a[i][N-1-j]; if (i==j) tc+=6'(a[i][j]); end end always_ff @(posedge clk) foreach (y[i,j]) y[i][j]<=t[i][j]; endmodule
module e2_acc #(parameter N=4,D=8)(input logic clk,rst_n,v,l,m, input logic [2:0] a, input logic signed [N-1:0][15:0] x, output logic signed [N-1:0][31:0] q, output logic qv, output logic [N-1:0] of);
 logic signed [31:0] mem [N][D]; logic [2:0] a1; logic v1,m1,l1; logic signed [N-1:0][15:0] x1; logic signed [31:0] r [N], s [N];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) {v1,m1,l1,qv}<=0; else begin v1<=v; m1<=m; l1<=l; qv<=v1&l1; end always_ff @(posedge clk) begin a1<=a; x1<=x; end
 for (genvar i=0;i<N;i++) begin logic signed [32:0] t; logic signed [31:0] fw; assign fw=(v1&&a1==a)?s[i]:mem[i][a]; always_ff @(posedge clk) r[i]<=fw; assign t=(m1?33'(r[i]):33'sd0)+33'(signed'(x1[i])); assign of[i]=t[32]^t[31]; assign s[i]=of[i]?{t[32],{31{~t[32]}}}:t[31:0]; always_ff @(posedge clk) if (v1) begin mem[i][a1]<=s[i]; if (l1) q[i]<=s[i]; end end
endmodule
module e2_lfsr(input logic clk,rst_n,ld, input logic [31:0] sd, output logic [31:0] q, output logic [31:0] c, input logic [31:0] d);
 localparam logic [31:0] P=32'hEDB88320; typedef logic [31:0] mt [32]; function automatic mt mk(); logic [31:0] m; for (int i=0;i<32;i++) begin m=32'b1<<i; for (int k=0;k<32;k++) m=(m>>1)^(m[0]?P:0); mk[i]=m; end endfunction localparam mt M=mk();
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q<=32'd1; c<='1; end else begin q<= ld?sd:{q[30:0],q[31]^q[21]^q[1]^q[0]}; for (int i=0;i<32;i++) begin automatic logic t=0; for (int j=0;j<32;j++) t^=(c[j]^d[j])&M[j][i]; c[i]<=t; end end endmodule
module e2_ptr(input logic clk,rst, input logic [2:0][3:0] stp, input logic [2:0][3:0] lim, input logic go, output logic signed [11:0] ad, output logic dn, output logic [2:0][3:0] ix);
 always_ff @(posedge clk) if (rst) begin ix<='0; ad<=-12'sd5; dn<=0; end else if (go) begin : lp dn<=0; for (int d=0;d<3;d++) begin if (ix[d]!=lim[d]) begin ix[d]<=ix[d]+1'b1; ad<=ad+12'(signed'(stp[d])); disable lp; end ix[d]<='0; end dn<=1; ad<=-12'sd5; end endmodule
module e2_ev(input logic clk,rst_n, input logic a_t, input logic [7:0] a_d, input logic b_r, output logic b_v, output logic [7:0] b_d, output logic a_k); logic [2:0] s; logic [7:0] h; logic k; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s<=0; b_v<=0; k<=0; end else begin s<={s[1:0],a_t}; if (s[2]^s[1]) begin h<=a_d; b_v<=1; end else if (b_r&b_v) begin b_v<=0; k<=~k; end end assign b_d=h, a_k=k; endmodule
