module t(input logic clk, rst_n, input logic [15:0] a, b, d, input logic [2:0] k, output logic [15:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [15:0] fa(input logic [15:0] x, input logic [15:0] y); logic [15:0] t; t = x & y; for (int i=0;i<8;i++) t[i] = t[i] ^ x[15-i]; return t; endfunction
 logic [15:0] q0, q1; logic [15:0] mm [4]; logic [3:0][15:0] pk;
 wire [16:0] c0;
 assign c0[0]=1'b1; for (genvar i=1;i<=16;i++) assign c0[i]=c0[i-1]&~b[i-1];
 wire [16:0] c1;
 assign c1[0]=1'b0; for (genvar i=1;i<=16;i++) if (i<=8) assign c1[i]=b[2*i-1]|q0[2*i-2]; else assign c1[i]=c1[i-8]&q0[i-1];
 wire [16:0] c2;
 assign c2[0]=1'b0; for (genvar i=1;i<=16;i++) if (i<=8) assign c2[i]=b[2*i-1]|q0[2*i-2]; else assign c2[i]=c2[i-8]&q0[i-1];
 wire [16:0] c3;
 assign c3[0]=1'b1; for (genvar i=1;i<=16;i++) assign c3[i]=c3[i-1]&~c0[i-1];
 always_comb begin if (c3[16]) y0 = c3[15:0]; else y0 = d; end
 always_comb begin y1 = '0; if (c1[16]) for (int i=0;i<16;i++) if (c3[i]) y1[15-i] = q1[i]; end
 always_comb begin pk = {c0[15:0],c2[15:0],c3[15:0],(q1 ^ c3[16:1])}; if (((q0 + d) > c1[15:0])) pk[k[1:0]] = c0[15:0]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (c1[16]) q0 <= (d + q0); if (c3[10]) q1 <= fa(q1,(q1 ^ c0[16:1])); else if (c3[7]) q1[0] <= c2[10]; end
 always_ff @(posedge clk) begin if (c0[0]) mm[c3[2:1]] <= (a + a); if (c2[15]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [15:0] v; v = b; case ({^c0,c2[16]}) 2'b01: v = a; 2'b10: v = fa(a,b); default: ; endcase y2 <= v; end assign f = {k[2],k[2],(c2[15:0] > c2[15:0]),c3[16],k[2],k[2],c1[16],c1[9]}; endmodule
