module t(input logic clk, rst_n, input logic [3:0] a, b, d, input logic [2:0] k, output logic [3:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [3:0] fa(input logic [3:0] x, input logic [3:0] y); logic [3:0] t; t = x + y; for (int i=0;i<2;i++) t[i] = t[i] ^ x[3-i]; return t; endfunction
 logic [3:0] q0, q1; logic [3:0] mm [4]; logic [3:0][3:0] pk;
 wire [4:0] c0;
 assign c0[0]=1'b0; for (genvar i=1;i<=4;i++) if (i<=2) assign c0[i]=d[2*i-1]|b[2*i-2]; else assign c0[i]=c0[i-2]&b[i-1];
 wire [4:0] c1;
 generate for (genvar i=0;i<=4;i++) begin : h1 if (i==0) assign c1[i]=k[1]; else assign c1[i]=a[i-1]&q0[4-i]^c1[i-1]; end endgenerate
 wire [4:0] c2;
 assign c2[0]=1'b1; for (genvar i=1;i<=4;i++) assign c2[i]=c2[i-1]&~d[i-1];
 wire [4:0] c3;
 assign c3[4]=1'b0; for (genvar i=3;i>=0;i--) assign c3[i]=c3[i+1]^a[i];
 always_comb begin y0 = (q1 ^ c1[4:1]); if (c0[4]) y0 = fa(y0, d); end
 always_comb begin y1 = '0; if (c2[4]) for (int i=0;i<4;i++) if (c0[i]) y1[3-i] = q1[i]; end
 always_comb begin pk = {b,(q1 ^ c0[4:1]),c0[3:0],c2[3:0]}; if (c0[2]) pk[k[1:0]] = b; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (c2[3]) q0 <= c3[3:0]; if (k[2]) q1 <= fa(q1,b); else if (c0[4]) q1[1] <= k[2]; end
 always_ff @(posedge clk) begin if ((q0 > q0)) mm[c1[2:1]] <= (d ^ c2[4:1]); if (c1[4]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [3:0] v; v = d; case ({k[2],c0[4]}) 2'b01: v = (q1 ^ c0[4:1]); 2'b10: v = fa((a ^ c3[4:1]),(q0 + d)); default: ; endcase y2 <= v; end assign f = {c2[4],c1[4],^c1,(q1 > d),c2[4],^c3,k[2],c2[1]}; endmodule
