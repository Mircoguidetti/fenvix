module t(input logic clk, rst_n, input logic [15:0] a, b, d, input logic [2:0] k, output logic [15:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [15:0] fa(input logic [15:0] x, input logic [15:0] y); logic [15:0] t; t = x ^ y; for (int i=0;i<8;i++) t[i] = t[i] ^ x[15-i]; return t; endfunction
 logic [15:0] q0, q1; logic [15:0] mm [4]; logic [3:0][15:0] pk;
 wire [16:0] c0;
 assign c0[0]=1'b0; for (genvar i=1;i<=16;i++) if (i<=8) assign c0[i]=a[2*i-1]|a[2*i-2]; else assign c0[i]=c0[i-8]&a[i-1];
 wire [16:0] c1;
 assign c1[16]=1'b0; for (genvar i=15;i>=0;i--) assign c1[i]=c1[i+1]^d[i];
 wire [16:0] c2;
 assign c2[0]=k[0]; for (genvar i=0;i<16;i++) assign c2[i+1]=(q0[i]&c0[i])|(c2[i]&(q0[i]^c0[i]));
 always_comb begin y0 = (q0 + b); case ({c1[16],c0[16]}) 2'b01: y0 = (d ^ c1[16:1]); 2'b10: y0 = fa((q0 + b),(a ^ c2[16:1])); default: ; endcase end
 always_comb begin y1 = '0; if (^c1) for (int i=0;i<16;i++) if (c2[i]) y1[15-i] = a[i]; end
 always_comb begin pk = {(q1 + d),c2[15:0],(d ^ c1[16:1]),c0[15:0]}; if (((a ^ c1[16:1]) > d)) pk[k[1:0]] = q1; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (^c2) q0 <= c1[15:0]; if (c0[16]) q1 <= fa(q1,(q1 ^ c0[16:1])); else if (^c0) q1[15] <= k[2]; end
 always_ff @(posedge clk) begin if (c1[16]) mm[c1[2:1]] <= b; if (c1[11]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [15:0] v; v = mm[c2[1:0]] ^ pk[k[1:0]]; y2 <= v; end assign f = {(c2[15:0] > b),k[2],((d + a) > (d + a)),c2[16],^c0,c2[10],((q1 + b) > (q0 + b)),^c2}; endmodule
