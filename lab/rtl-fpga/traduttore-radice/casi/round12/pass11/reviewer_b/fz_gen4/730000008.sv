module t(input logic clk, rst_n, input logic [15:0] a, b, d, input logic [2:0] k, output logic [15:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [15:0] fa(input logic [15:0] x, input logic [15:0] y); logic [15:0] t; t = x & y; for (int i=0;i<8;i++) t[i] = t[i] ^ x[15-i]; return t; endfunction
 logic [15:0] q0, q1; logic [15:0] mm [4]; logic [3:0][15:0] pk;
 wire [16:0] c0;
 assign c0[0]=^q0; for (genvar i=1;i<=16;i++) begin : g0 wire z; assign z=c0[i-1]?q0[i-1]:q1[i-1]; assign c0[i]=z^k[i%3]; end
 wire [16:0] c1;
 assign c1[0]=^a; for (genvar i=1;i<=16;i++) begin : g1 wire z; assign z=c1[i-1]?a[i-1]:d[i-1]; assign c1[i]=z^k[i%3]; end
 wire [16:0] c2;
 assign c2[0]=1'b0; for (genvar i=1;i<=16;i++) if (i<=8) assign c2[i]=c0[2*i-1]|q1[2*i-2]; else assign c2[i]=c2[i-8]&q1[i-1];
 always_comb begin y0 = '0; for (int i=0;i<16;i++) if (c0[i]) y0 = y0 ^ (q1 >> (i%4)); end
 always_comb begin y1 = '0; if (^c1) for (int i=0;i<16;i++) if (c0[i]) y1[15-i] = q1[i]; end
 always_comb begin pk = {(q0 + d),c2[15:0],(q0 + b),c2[15:0]}; if (k[2]) pk[k[1:0]] = (b ^ c1[16:1]); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (k[2]) q0 <= q1; if (c1[13]) q1 <= fa(q1,(a + b)); else if (^c1) q1[12] <= (q1 > a); end
 always_ff @(posedge clk) begin if (k[2]) mm[c1[2:1]] <= q0; if (k[2]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [15:0] v; v = '0; if (c2[16]) for (int i=0;i<16;i++) if (c1[i]) v[15-i] = q1[i]; y2 <= v; end assign f = {(c1[15:0] > q1),((d ^ c2[16:1]) > (b ^ c1[16:1])),c0[10],^c2,c0[4],c2[16],(a > a),^c2}; endmodule
