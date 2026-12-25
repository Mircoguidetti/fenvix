module t(input logic clk, rst_n, input logic [15:0] a, b, d, input logic [2:0] k, output logic [15:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [15:0] fa(input logic [15:0] x, input logic [15:0] y); logic [15:0] t; t = x + y; for (int i=0;i<8;i++) t[i] = t[i] ^ x[15-i]; return t; endfunction
 logic [15:0] q0, q1; logic [15:0] mm [4]; logic [3:0][15:0] pk;
 wire [16:0] c0;
 assign c0[0]=1'b1; for (genvar i=1;i<=16;i++) assign c0[i]=c0[i-1]&~q1[i-1];
 wire [16:0] c1;
 assign c1[0]=k[0]; for (genvar i=0;i<16;i++) assign c1[i+1]=(a[i]&d[i])|(c1[i]&(a[i]^d[i]));
 wire [16:0] c2;
 assign c2[0]=^c0; for (genvar i=1;i<=16;i++) begin : g2 wire z; assign z=c2[i-1]?c0[i-1]:q0[i-1]; assign c2[i]=z^k[i%3]; end
 wire [16:0] c3;
 assign c3[0]=k[0]; for (genvar i=0;i<16;i++) assign c3[i+1]=(c2[i]&d[i])|(c3[i]&(c2[i]^d[i]));
 always_comb begin y0 = '0; if (^c1) for (int i=0;i<16;i++) if (c3[i]) y0[15-i] = d[i]; end
 always_comb begin y1 = (a ^ c1[16:1]); if (k[2]) y1 = fa(y1, (a + b)); end
 always_comb begin pk = {c2[15:0],(a ^ c0[16:1]),c0[15:0],q0}; if (k[2]) pk[k[1:0]] = q0; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (c3[5]) q0 <= (q1 ^ c1[16:1]); if (c1[4]) q1 <= fa(q1,(q1 ^ c1[16:1])); else if (c3[16]) q1[1] <= ^c1; end
 always_ff @(posedge clk) begin if (k[2]) mm[c1[2:1]] <= c3[15:0]; if (c0[15]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [15:0] v; v = (q1 + a); if (c0[1]) v = fa(v, (d + q0)); y2 <= v; end assign f = {k[2],c0[0],c2[11],^c3,k[2],k[2],k[2],(a > (q0 + d))}; endmodule
