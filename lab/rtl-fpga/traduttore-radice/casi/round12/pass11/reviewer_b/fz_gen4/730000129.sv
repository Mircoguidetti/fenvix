module t(input logic clk, rst_n, input logic [7:0] a, b, d, input logic [2:0] k, output logic [7:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [7:0] fa(input logic [7:0] x, input logic [7:0] y); logic [7:0] t; t = x - y; for (int i=0;i<4;i++) t[i] = t[i] ^ x[7-i]; return t; endfunction
 logic [7:0] q0, q1; logic [7:0] mm [4]; logic [3:0][7:0] pk;
 wire [8:0] c0;
 assign c0[0]=^d; for (genvar i=1;i<=8;i++) begin : g0 wire z; assign z=c0[i-1]?d[i-1]:b[i-1]; assign c0[i]=z^k[i%3]; end
 wire [8:0] c1;
 assign c1[0]=k[0]; for (genvar i=0;i<8;i++) assign c1[i+1]=(b[i]&d[i])|(c1[i]&(b[i]^d[i]));
 wire [8:0] c2;
 assign c2[8]=1'b0; for (genvar i=7;i>=0;i--) assign c2[i]=c2[i+1]^d[i];
 wire [8:0] c3;
 assign c3[0]=^c2; for (genvar i=1;i<=8;i++) begin : g3 wire z; assign z=c3[i-1]?c2[i-1]:b[i-1]; assign c3[i]=z^k[i%3]; end
 always_comb begin y0 = '0; if (^c3) for (int i=0;i<8;i++) if (c2[i]) y0[7-i] = a[i]; end
 always_comb begin y1 = '0; if ((c0[7:0] > (b + b))) for (int i=0;i<8;i++) if (c2[i]) y1[7-i] = b[i]; end
 always_comb begin pk = {(b + d),c2[7:0],(a + a),(d ^ c0[8:1])}; if (k[2]) pk[k[1:0]] = (d ^ c3[8:1]); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (c0[8]) q0 <= d; if (c2[6]) q1 <= fa(q1,(q1 ^ c3[8:1])); else if (c1[8]) q1[0] <= ^c1; end
 always_ff @(posedge clk) begin if (c2[8]) mm[c0[2:1]] <= (q1 + a); if (^c2) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [7:0] v; v = '0; for (int i=0;i<8;i++) if (c0[i]) v = v ^ (a >> (i%4)); y2 <= v; end assign f = {^c0,((d ^ c3[8:1]) > (q0 + a)),k[2],c0[6],k[2],c3[8],k[2],c3[8]}; endmodule
