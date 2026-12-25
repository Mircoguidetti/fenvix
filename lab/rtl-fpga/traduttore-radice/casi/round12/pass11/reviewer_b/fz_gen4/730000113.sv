module t(input logic clk, rst_n, input logic [3:0] a, b, d, input logic [2:0] k, output logic [3:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [3:0] fa(input logic [3:0] x, input logic [3:0] y); logic [3:0] t; t = x - y; for (int i=0;i<2;i++) t[i] = t[i] ^ x[3-i]; return t; endfunction
 logic [3:0] q0, q1; logic [3:0] mm [4]; logic [3:0][3:0] pk;
 wire [4:0] c0;
 assign c0[4]=1'b0; for (genvar i=3;i>=0;i--) assign c0[i]=c0[i+1]^d[i];
 wire [4:0] c1;
 assign c1[0]=^c0; for (genvar i=1;i<=4;i++) begin : g1 wire z; assign z=c1[i-1]?c0[i-1]:q1[i-1]; assign c1[i]=z^k[i%3]; end
 always_comb begin y0 = '0; if (c1[4]) for (int i=0;i<4;i++) if (c0[i]) y0[3-i] = q0[i]; end
 always_comb begin y1 = (b + b); if ((c1[3:0] > (a ^ c1[4:1]))) y1 = y1 + (q0 + d); else if (c0[4]) y1[0] = c0[1]; end
 always_comb begin pk = {(q0 + b),c0[3:0],(b + a),(b ^ c0[4:1])}; if (^c0) pk[k[1:0]] = c0[3:0]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (k[2]) q0 <= a; if (c0[1]) q1 <= fa(q1,(q1 + a)); else if (k[2]) q1[2] <= ^c0; end
 always_ff @(posedge clk) begin if (^c0) mm[c1[2:1]] <= (b + d); if (((d ^ c1[4:1]) > c1[3:0])) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [3:0] v; v = (d + d); case ({k[2],((q1 ^ c0[4:1]) > (a + q0))}) 2'b01: v = (d ^ c0[4:1]); 2'b10: v = fa(c0[3:0],(d + q1)); default: ; endcase y2 <= v; end assign f = {^c0,c1[2],^c1,c1[4],((a ^ c0[4:1]) > (a + q0)),k[2],c0[4],^c1}; endmodule
