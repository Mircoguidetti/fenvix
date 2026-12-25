module t(input logic clk, rst_n, input logic [7:0] a, b, d, input logic [2:0] k, output logic [7:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [7:0] fa(input logic [7:0] x, input logic [7:0] y); logic [7:0] t; t = x + y; for (int i=0;i<4;i++) t[i] = t[i] ^ x[7-i]; return t; endfunction
 logic [7:0] q0, q1; logic [7:0] mm [4]; logic [3:0][7:0] pk;
 wire [8:0] c0;
 assign c0[0]=^q0; for (genvar i=1;i<=8;i++) begin : g0 wire z; assign z=c0[i-1]?q0[i-1]:q0[i-1]; assign c0[i]=z^k[i%3]; end
 wire [8:0] c1;
 assign c1[0]=^b; for (genvar i=1;i<=8;i++) begin : g1 wire z; assign z=c1[i-1]?b[i-1]:d[i-1]; assign c1[i]=z^k[i%3]; end
 wire [8:0] c2;
 assign c2[0]=1'b0; for (genvar i=1;i<=8;i++) if (i<=4) assign c2[i]=a[2*i-1]|b[2*i-2]; else assign c2[i]=c2[i-4]&b[i-1];
 wire [8:0] c3;
 assign c3[0]=1'b0; for (genvar i=1;i<=8;i++) if (i<=4) assign c3[i]=b[2*i-1]|c2[2*i-2]; else assign c3[i]=c3[i-4]&c2[i-1];
 always_comb begin y0 = a; if (c3[0]) y0 = fa(y0, b); end
 always_comb begin y1 = '0; if (^c2) for (int i=0;i<8;i++) if (c0[i]) y1[7-i] = d[i]; end
 always_comb begin pk = {(b + b),q1,d,q1}; if ((c2[7:0] > (q1 ^ c3[8:1]))) pk[k[1:0]] = c1[7:0]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (k[2]) q0 <= (a + d); if (^c0) q1 <= fa(q1,c0[7:0]); else if (c3[8]) q1[4] <= k[2]; end
 always_ff @(posedge clk) begin if (c1[3]) mm[c2[2:1]] <= (q1 ^ c1[8:1]); if (c0[1]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [7:0] v; v = q1; if (((d + a) > (q0 + d))) v = v + c2[7:0]; else if (^c0) v[5] = ^c2; y2 <= v; end assign f = {(q0 > c3[7:0]),c2[8],k[2],^c3,c0[8],c2[8],c0[8],((d + q1) > (a ^ c0[8:1]))}; endmodule
