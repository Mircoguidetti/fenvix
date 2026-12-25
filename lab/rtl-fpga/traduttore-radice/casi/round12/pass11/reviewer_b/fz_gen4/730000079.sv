module t(input logic clk, rst_n, input logic [15:0] a, b, d, input logic [2:0] k, output logic [15:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [15:0] fa(input logic [15:0] x, input logic [15:0] y); logic [15:0] t; t = x ^ y; for (int i=0;i<8;i++) t[i] = t[i] ^ x[15-i]; return t; endfunction
 logic [15:0] q0, q1; logic [15:0] mm [4]; logic [3:0][15:0] pk;
 wire [16:0] c0;
 assign c0[0]=1'b1; for (genvar i=1;i<=16;i++) assign c0[i]=c0[i-1]&~q1[i-1];
 wire [16:0] c1;
 assign c1[0]=1'b1; for (genvar i=1;i<=16;i++) assign c1[i]=c1[i-1]&~q0[i-1];
 wire [16:0] c2;
 assign c2[0]=^a; for (genvar i=1;i<=16;i++) begin : g2 wire z; assign z=c2[i-1]?a[i-1]:a[i-1]; assign c2[i]=z^k[i%3]; end
 always_comb begin y0 = '0; if ((c2[15:0] > (a ^ c1[16:1]))) for (int i=0;i<16;i++) if (c2[i]) y0[15-i] = d[i]; end
 always_comb begin y1 = (q0 ^ c0[16:1]); if (c1[10]) y1 = y1 + d; else if ((q0 > c0[15:0])) y1[2] = ((q0 + b) > (q0 ^ c0[16:1])); end
 always_comb begin pk = {c2[15:0],(a ^ c1[16:1]),b,c0[15:0]}; if (c0[16]) pk[k[1:0]] = (b ^ c1[16:1]); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (^c1) q0 <= (q1 + b); if (c2[16]) q1 <= fa(q1,(a + a)); else if (^c0) q1[4] <= k[2]; end
 always_ff @(posedge clk) begin if (c1[8]) mm[c0[2:1]] <= (d ^ c2[16:1]); if (^c0) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [15:0] v; v = b; case ({c0[12],k[2]}) 2'b01: v = (b + a); 2'b10: v = fa((q1 + b),c1[15:0]); default: ; endcase y2 <= v; end assign f = {(a > c0[15:0]),c0[16],((b + d) > c1[15:0]),k[2],(d > c2[15:0]),c0[4],^c0,c2[8]}; endmodule
