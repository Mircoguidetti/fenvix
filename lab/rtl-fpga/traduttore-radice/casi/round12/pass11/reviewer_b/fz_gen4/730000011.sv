module t(input logic clk, rst_n, input logic [7:0] a, b, d, input logic [2:0] k, output logic [7:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [7:0] fa(input logic [7:0] x, input logic [7:0] y); logic [7:0] t; t = x ^ y; for (int i=0;i<4;i++) t[i] = t[i] ^ x[7-i]; return t; endfunction
 logic [7:0] q0, q1; logic [7:0] mm [4]; logic [3:0][7:0] pk;
 wire [8:0] c0;
 assign c0[0]=1'b0; for (genvar i=1;i<=8;i++) if (i<=4) assign c0[i]=q1[2*i-1]|d[2*i-2]; else assign c0[i]=c0[i-4]&d[i-1];
 wire [8:0] c1;
 assign c1[0]=^q1; for (genvar i=1;i<=8;i++) begin : g1 wire z; assign z=c1[i-1]?q1[i-1]:a[i-1]; assign c1[i]=z^k[i%3]; end
 wire [8:0] c2;
 generate for (genvar i=0;i<=8;i++) begin : h2 if (i==0) assign c2[i]=k[1]; else assign c2[i]=c0[i-1]&q0[8-i]^c2[i-1]; end endgenerate
 always_comb begin y0 = b; case ({(c2[7:0] > q0),c2[8]}) 2'b01: y0 = (b ^ c2[8:1]); 2'b10: y0 = fa((b ^ c0[8:1]),c0[7:0]); default: ; endcase end
 always_comb begin y1 = '0; if (^c0) for (int i=0;i<8;i++) if (c2[i]) y1[7-i] = q1[i]; end
 always_comb begin pk = {(a ^ c2[8:1]),a,(d ^ c2[8:1]),c2[7:0]}; if (c0[8]) pk[k[1:0]] = c2[7:0]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (c0[2]) q0 <= (a + q0); if (^c2) q1 <= fa(q1,(a ^ c1[8:1])); else if (c1[4]) q1[3] <= (b > (b ^ c2[8:1])); end
 always_ff @(posedge clk) begin if (c1[8]) mm[c2[2:1]] <= (a ^ c0[8:1]); if (c2[8]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [7:0] v; v = a; if (c1[8]) v = fa(v, d); y2 <= v; end assign f = {c1[0],c0[8],c0[8],((d ^ c1[8:1]) > c2[7:0]),((d + a) > b),^c1,c2[0],k[2]}; endmodule
