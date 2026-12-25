module t(input logic clk, rst_n, input logic [3:0] a, b, d, input logic [2:0] k, output logic [3:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [3:0] fa(input logic [3:0] x, input logic [3:0] y); logic [3:0] t; t = x - y; for (int i=0;i<2;i++) t[i] = t[i] ^ x[3-i]; return t; endfunction
 logic [3:0] q0, q1; logic [3:0] mm [4]; logic [3:0][3:0] pk;
 wire [4:0] c0;
 assign c0[0]=1'b1; for (genvar i=1;i<=4;i++) assign c0[i]=c0[i-1]&~a[i-1];
 wire [4:0] c1;
 assign c1[0]=1'b0; for (genvar i=1;i<=4;i++) if (i<=2) assign c1[i]=c0[2*i-1]|c0[2*i-2]; else assign c1[i]=c1[i-2]&c0[i-1];
 wire [4:0] c2;
 assign c2[0]=^a; for (genvar i=1;i<=4;i++) begin : g2 wire z; assign z=c2[i-1]?a[i-1]:c1[i-1]; assign c2[i]=z^k[i%3]; end
 always_comb begin y0 = (d ^ c0[4:1]); case ({c2[4],(q0 > (a + d))}) 2'b01: y0 = c1[3:0]; 2'b10: y0 = fa(c1[3:0],(q1 + d)); default: ; endcase end
 always_comb begin y1 = '0; if (((a ^ c0[4:1]) > (d + a))) for (int i=0;i<4;i++) if (c0[i]) y1[3-i] = q1[i]; end
 always_comb begin pk = {c2[3:0],b,c0[3:0],q1}; if ((q1 > c1[3:0])) pk[k[1:0]] = (q0 ^ c1[4:1]); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (c0[4]) q0 <= (q0 ^ c2[4:1]); if (^c1) q1 <= fa(q1,c0[3:0]); else if (((a + q1) > c1[3:0])) q1[1] <= c0[4]; end
 always_ff @(posedge clk) begin if (((q0 ^ c1[4:1]) > (q0 ^ c2[4:1]))) mm[c1[2:1]] <= c0[3:0]; if (^c1) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [3:0] v; v = a; case ({k[2],c0[0]}) 2'b01: v = b; 2'b10: v = fa((q0 ^ c2[4:1]),c0[3:0]); default: ; endcase y2 <= v; end assign f = {c1[4],k[2],((a ^ c2[4:1]) > (d ^ c0[4:1])),(c0[3:0] > (a ^ c2[4:1])),k[2],c0[2],^c1,^c1}; endmodule
