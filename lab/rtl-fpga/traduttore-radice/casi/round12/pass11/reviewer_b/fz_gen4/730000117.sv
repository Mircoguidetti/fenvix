module t(input logic clk, rst_n, input logic [3:0] a, b, d, input logic [2:0] k, output logic [3:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [3:0] fa(input logic [3:0] x, input logic [3:0] y); logic [3:0] t; t = x + y; for (int i=0;i<2;i++) t[i] = t[i] ^ x[3-i]; return t; endfunction
 logic [3:0] q0, q1; logic [3:0] mm [4]; logic [3:0][3:0] pk;
 wire [4:0] c0;
 assign c0[4]=1'b0; for (genvar i=3;i>=0;i--) assign c0[i]=c0[i+1]^q0[i];
 wire [4:0] c1;
 assign c1[0]=1'b0; for (genvar i=0;i<4;i++) assign c1[i+1]=(b[i]&d[i])|(c1[i]&(b[i]^d[i]));
 wire [4:0] c2;
 assign c2[0]=1'b1; for (genvar i=1;i<=4;i++) assign c2[i]=c2[i-1]&~q1[i-1];
 wire [4:0] c3;
 generate for (genvar i=0;i<=4;i++) begin : h3 if (i==0) assign c3[i]=k[1]; else assign c3[i]=a[i-1]&q1[4-i]^c3[i-1]; end endgenerate
 always_comb begin y0 = '0; for (int i=0;i<4;i++) if (c3[i]) y0 = y0 ^ (a >> (i%4)); end
 always_comb begin y1 = '0; if ((c1[3:0] > (a + b))) for (int i=0;i<4;i++) if (c3[i]) y1[3-i] = q1[i]; end
 always_comb begin pk = {a,c0[3:0],(d + q1),q1}; if (c1[4]) pk[k[1:0]] = d; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (^c2) q0 <= (a ^ c2[4:1]); if ((q0 > (q0 + a))) q1 <= fa(q1,(q0 ^ c3[4:1])); else if (c2[4]) q1[2] <= c1[2]; end
 always_ff @(posedge clk) begin if (c1[4]) mm[c2[2:1]] <= c0[3:0]; if (^c1) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [3:0] v; v = q0; if (^c0) v = fa(v, (q1 ^ c1[4:1])); y2 <= v; end assign f = {c2[4],c3[3],k[2],^c1,^c2,(c2[3:0] > (d ^ c1[4:1])),c1[2],(d > c1[3:0])}; endmodule
