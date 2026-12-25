module t(input logic clk, rst_n, input logic [3:0] a, b, d, input logic [2:0] k, output logic [3:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [3:0] fa(input logic [3:0] x, input logic [3:0] y); logic [3:0] t; t = x - y; for (int i=0;i<2;i++) t[i] = t[i] ^ x[3-i]; return t; endfunction
 logic [3:0] q0, q1; logic [3:0] mm [4]; logic [3:0][3:0] pk;
 wire [4:0] c0;
 assign c0[4]=1'b0; for (genvar i=3;i>=0;i--) assign c0[i]=c0[i+1]^b[i];
 wire [4:0] c1;
 assign c1[0]=1'b1; for (genvar i=1;i<=4;i++) assign c1[i]=c1[i-1]&~d[i-1];
 always_comb begin y0 = '0; if (((q0 ^ c1[4:1]) > c0[3:0])) for (int i=0;i<4;i++) if (c0[i]) y0[3-i] = q0[i]; end
 always_comb begin y1 = '0; if (c0[0]) for (int i=0;i<4;i++) if (c1[i]) y1[3-i] = d[i]; end
 always_comb begin pk = {(a + q1),(q1 ^ c0[4:1]),(q0 + q0),c1[3:0]}; if (c0[3]) pk[k[1:0]] = c0[3:0]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (^c1) q0 <= (q0 + d); if (^c1) q1 <= fa(q1,c1[3:0]); else if (c1[4]) q1[1] <= ((d ^ c0[4:1]) > c1[3:0]); end
 always_ff @(posedge clk) begin if ((d > (q0 ^ c1[4:1]))) mm[c1[2:1]] <= (q1 ^ c1[4:1]); if (c0[4]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [3:0] v; v = mm[c0[1:0]] ^ pk[k[1:0]]; y2 <= v; end assign f = {k[2],c1[4],c0[4],(c1[3:0] > q0),c1[1],k[2],k[2],c1[4]}; endmodule
