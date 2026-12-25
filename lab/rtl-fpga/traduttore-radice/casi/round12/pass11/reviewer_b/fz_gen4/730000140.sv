module t(input logic clk, rst_n, input logic [7:0] a, b, d, input logic [2:0] k, output logic [7:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [7:0] fa(input logic [7:0] x, input logic [7:0] y); logic [7:0] t; t = x ^ y; for (int i=0;i<4;i++) t[i] = t[i] ^ x[7-i]; return t; endfunction
 logic [7:0] q0, q1; logic [7:0] mm [4]; logic [3:0][7:0] pk;
 wire [8:0] c0;
 generate for (genvar i=0;i<=8;i++) begin : h0 if (i==0) assign c0[i]=k[1]; else assign c0[i]=d[i-1]&q1[8-i]^c0[i-1]; end endgenerate
 wire [8:0] c1;
 assign c1[0]=^b; for (genvar i=1;i<=8;i++) begin : g1 wire z; assign z=c1[i-1]?b[i-1]:a[i-1]; assign c1[i]=z^k[i%3]; end
 wire [8:0] c2;
 assign c2[0]=k[0]; for (genvar i=0;i<8;i++) assign c2[i+1]=(d[i]&q1[i])|(c2[i]&(d[i]^q1[i]));
 wire [8:0] c3;
 assign c3[8]=1'b0; for (genvar i=7;i>=0;i--) assign c3[i]=c3[i+1]^q1[i];
 always_comb begin y0 = '0; if ((c2[7:0] > (a ^ c3[8:1]))) for (int i=0;i<8;i++) if (c0[i]) y0[7-i] = d[i]; end
 always_comb begin y1 = d; if (((b ^ c1[8:1]) > (d + q0))) y1 = fa(y1, (b + b)); end
 always_comb begin pk = {(d ^ c3[8:1]),c3[7:0],b,(d ^ c1[8:1])}; if (c1[5]) pk[k[1:0]] = (q0 + b); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (c1[8]) q0 <= c2[7:0]; if (c3[8]) q1 <= fa(q1,(q0 + q0)); else if (k[2]) q1[5] <= ((q1 ^ c1[8:1]) > (d ^ c2[8:1])); end
 always_ff @(posedge clk) begin if (c0[2]) mm[c3[2:1]] <= c0[7:0]; if (c0[8]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [7:0] v; v = '0; for (int i=0;i<8;i++) if (c0[i]) v = v ^ (d >> (i%4)); y2 <= v; end assign f = {c2[4],((a + b) > c3[7:0]),c0[0],^c3,c1[8],((b ^ c1[8:1]) > (a ^ c3[8:1])),^c0,^c2}; endmodule
