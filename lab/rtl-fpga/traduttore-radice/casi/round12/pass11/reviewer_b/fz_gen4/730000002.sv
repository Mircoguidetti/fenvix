module t(input logic clk, rst_n, input logic [7:0] a, b, d, input logic [2:0] k, output logic [7:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [7:0] fa(input logic [7:0] x, input logic [7:0] y); logic [7:0] t; t = x & y; for (int i=0;i<4;i++) t[i] = t[i] ^ x[7-i]; return t; endfunction
 logic [7:0] q0, q1; logic [7:0] mm [4]; logic [3:0][7:0] pk;
 wire [8:0] c0;
 assign c0[0]=1'b0; for (genvar i=1;i<=8;i++) if (i<=4) assign c0[i]=q0[2*i-1]|q0[2*i-2]; else assign c0[i]=c0[i-4]&q0[i-1];
 wire [8:0] c1;
 generate for (genvar i=0;i<=8;i++) begin : h1 if (i==0) assign c1[i]=k[1]; else assign c1[i]=a[i-1]&c0[8-i]^c1[i-1]; end endgenerate
 wire [8:0] c2;
 assign c2[8]=1'b0; for (genvar i=7;i>=0;i--) assign c2[i]=c2[i+1]^b[i];
 always_comb begin y0 = '0; if (c0[8]) for (int i=0;i<8;i++) if (c0[i]) y0[7-i] = q1[i]; end
 always_comb begin if (^c2) y1 = c0[7:0]; else y1 = (q1 + b); end
 always_comb begin pk = {q0,(q1 ^ c0[8:1]),(q0 + q0),(b + q1)}; if (^c0) pk[k[1:0]] = q0; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (((q0 ^ c2[8:1]) > (a + q0))) q0 <= d; if (c1[8]) q1 <= fa(q1,d); else if (c1[4]) q1[1] <= k[2]; end
 always_ff @(posedge clk) begin if (^c2) mm[c2[2:1]] <= b; if (c2[8]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [7:0] v; v = (q1 ^ c0[8:1]); case ({c0[8],c2[8]}) 2'b01: v = d; 2'b10: v = fa((q0 ^ c1[8:1]),(a ^ c2[8:1])); default: ; endcase y2 <= v; end assign f = {((b ^ c2[8:1]) > q0),c2[8],k[2],c0[8],^c0,^c2,c0[8],^c0}; endmodule
