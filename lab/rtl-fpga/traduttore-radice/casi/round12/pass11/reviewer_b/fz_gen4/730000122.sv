module t(input logic clk, rst_n, input logic [15:0] a, b, d, input logic [2:0] k, output logic [15:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [15:0] fa(input logic [15:0] x, input logic [15:0] y); logic [15:0] t; t = x + y; for (int i=0;i<8;i++) t[i] = t[i] ^ x[15-i]; return t; endfunction
 logic [15:0] q0, q1; logic [15:0] mm [4]; logic [3:0][15:0] pk;
 wire [16:0] c0;
 assign c0[0]=k[0]; for (genvar i=0;i<16;i++) assign c0[i+1]=(b[i]&b[i])|(c0[i]&(b[i]^b[i]));
 wire [16:0] c1;
 assign c1[0]=^a; for (genvar i=1;i<=16;i++) begin : g1 wire z; assign z=c1[i-1]?a[i-1]:b[i-1]; assign c1[i]=z^k[i%3]; end
 wire [16:0] c2;
 assign c2[16]=1'b0; for (genvar i=15;i>=0;i--) assign c2[i]=c2[i+1]^q1[i];
 wire [16:0] c3;
 assign c3[0]=1'b1; for (genvar i=1;i<=16;i++) assign c3[i]=c3[i-1]&~c0[i-1];
 always_comb begin y0 = d; if (k[2]) y0 = fa(y0, c3[15:0]); end
 always_comb begin y1 = '0; if (c1[8]) for (int i=0;i<16;i++) if (c1[i]) y1[15-i] = d[i]; end
 always_comb begin pk = {(q1 ^ c3[16:1]),b,(q0 ^ c1[16:1]),c0[15:0]}; if (^c0) pk[k[1:0]] = c1[15:0]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (k[2]) q0 <= c0[15:0]; if (k[2]) q1 <= fa(q1,a); else if (c0[3]) q1[8] <= k[2]; end
 always_ff @(posedge clk) begin if (^c1) mm[c0[2:1]] <= c0[15:0]; if (k[2]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [15:0] v; v = (d ^ c3[16:1]); if (c3[6]) v = fa(v, c1[15:0]); y2 <= v; end assign f = {c3[6],c3[16],(c2[15:0] > (q0 + q1)),c1[8],((q1 ^ c1[16:1]) > (b ^ c2[16:1])),k[2],k[2],c3[16]}; endmodule
