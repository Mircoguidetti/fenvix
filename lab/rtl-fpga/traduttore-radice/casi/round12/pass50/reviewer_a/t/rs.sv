module t #(parameter N=32,K=16)(input clk, rst, en, input [7:0] d, input [N-1:0][7:0] a, b, output logic [K-1:0][7:0] p, output logic [N-1:0][7:0] y);
 function automatic [7:0] gm(input [7:0] a,b); logic [7:0] t; t=a; gm=0; for (int i=0;i<8;i++) begin if (b[i]) gm^=t; t = {t[6:0],1'b0} ^ (t[7]?8'h1d:8'h0); end endfunction
 localparam logic [K-1:0][7:0] G = {8'd1,8'd59,8'd13,8'd104,8'd189,8'd68,8'd209,8'd30,8'd8,8'd163,8'd65,8'd41,8'd229,8'd98,8'd50,8'd36};
 wire [7:0] fb = d ^ p[K-1]; always_ff @(posedge clk) if (rst) p<='0; else if (en) for (int i=0;i<K;i++) p[i] <= (i==0?8'h0:p[i-1]) ^ gm(fb,G[i]);
 always_ff @(posedge clk) begin logic [7:0] s; s=0; for (int i=0;i<N;i++) begin s ^= gm(a[i],b[i]); y[i]<=s; end end endmodule
