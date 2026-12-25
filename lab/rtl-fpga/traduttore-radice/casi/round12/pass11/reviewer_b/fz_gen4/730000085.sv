module t(input logic clk, rst_n, input logic [3:0] a, b, d, input logic [2:0] k, output logic [3:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [3:0] fa(input logic [3:0] x, input logic [3:0] y); logic [3:0] t; t = x & y; for (int i=0;i<2;i++) t[i] = t[i] ^ x[3-i]; return t; endfunction
 logic [3:0] q0, q1; logic [3:0] mm [4]; logic [3:0][3:0] pk;
 wire [4:0] c0;
 generate for (genvar i=0;i<=4;i++) begin : h0 if (i==0) assign c0[i]=k[1]; else assign c0[i]=d[i-1]&q1[4-i]^c0[i-1]; end endgenerate
 wire [4:0] c1;
 assign c1[4]=1'b0; for (genvar i=3;i>=0;i--) assign c1[i]=c1[i+1]^q1[i];
 wire [4:0] c2;
 assign c2[0]=1'b0; for (genvar i=0;i<4;i++) assign c2[i+1]=(a[i]&c1[i])|(c2[i]&(a[i]^c1[i]));
 always_comb begin y0 = '0; if (^c0) for (int i=0;i<4;i++) if (c0[i]) y0[3-i] = q1[i]; end
 always_comb begin y1 = (d + d); if (^c0) y1 = fa(y1, (d ^ c2[4:1])); end
 always_comb begin pk = {(b + q1),c0[3:0],a,q0}; if (c0[4]) pk[k[1:0]] = a; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if ((a > q0)) q0 <= c2[3:0]; if (^c1) q1 <= fa(q1,q0); else if (k[2]) q1[0] <= ^c2; end
 always_ff @(posedge clk) begin if (c2[4]) mm[c2[2:1]] <= c1[3:0]; if (^c0) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [3:0] v; v = (q0 + q0); case ({c2[1],c1[4]}) 2'b01: v = (a + a); 2'b10: v = fa(d,b); default: ; endcase y2 <= v; end assign f = {c0[4],^c0,k[2],c1[2],c2[0],(a > (q1 ^ c1[4:1])),k[2],c2[4]}; endmodule
