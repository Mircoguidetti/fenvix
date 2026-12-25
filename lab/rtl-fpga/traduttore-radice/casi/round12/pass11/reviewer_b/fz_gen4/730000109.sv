module t(input logic clk, rst_n, input logic [15:0] a, b, d, input logic [2:0] k, output logic [15:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [15:0] fa(input logic [15:0] x, input logic [15:0] y); logic [15:0] t; t = x - y; for (int i=0;i<8;i++) t[i] = t[i] ^ x[15-i]; return t; endfunction
 logic [15:0] q0, q1; logic [15:0] mm [4]; logic [3:0][15:0] pk;
 wire [16:0] c0;
 assign c0[16]=1'b0; for (genvar i=15;i>=0;i--) assign c0[i]=c0[i+1]^q0[i];
 wire [16:0] c1;
 generate for (genvar i=0;i<=16;i++) begin : h1 if (i==0) assign c1[i]=k[1]; else assign c1[i]=q0[i-1]&a[16-i]^c1[i-1]; end endgenerate
 wire [16:0] c2;
 assign c2[0]=1'b1; for (genvar i=1;i<=16;i++) assign c2[i]=c2[i-1]&~q1[i-1];
 always_comb begin y0 = '0; if (((b + b) > (q0 ^ c1[16:1]))) for (int i=0;i<16;i++) if (c1[i]) y0[15-i] = q0[i]; end
 always_comb begin y1 = q1; if (c1[16]) y1 = fa(y1, a); end
 always_comb begin pk = {(d + q0),(q0 ^ c0[16:1]),(a + q0),(q0 ^ c2[16:1])}; if (^c1) pk[k[1:0]] = c0[15:0]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (^c2) q0 <= (d + q0); if (^c2) q1 <= fa(q1,(q0 + b)); else if (c1[4]) q1[10] <= ^c2; end
 always_ff @(posedge clk) begin if (c2[1]) mm[c2[2:1]] <= b; if (^c1) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [15:0] v; v = q0; if (k[2]) v = v + c0[15:0]; else if (^c2) v[1] = c2[16]; y2 <= v; end assign f = {k[2],c2[6],c2[16],k[2],^c0,c1[7],c1[12],c1[7]}; endmodule
