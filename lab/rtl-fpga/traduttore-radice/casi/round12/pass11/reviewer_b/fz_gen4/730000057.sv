module t(input logic clk, rst_n, input logic [3:0] a, b, d, input logic [2:0] k, output logic [3:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [3:0] fa(input logic [3:0] x, input logic [3:0] y); logic [3:0] t; t = x & y; for (int i=0;i<2;i++) t[i] = t[i] ^ x[3-i]; return t; endfunction
 logic [3:0] q0, q1; logic [3:0] mm [4]; logic [3:0][3:0] pk;
 wire [4:0] c0;
 assign c0[4]=1'b0; for (genvar i=3;i>=0;i--) assign c0[i]=c0[i+1]^a[i];
 wire [4:0] c1;
 assign c1[0]=^q0; for (genvar i=1;i<=4;i++) begin : g1 wire z; assign z=c1[i-1]?q0[i-1]:c0[i-1]; assign c1[i]=z^k[i%3]; end
 wire [4:0] c2;
 assign c2[0]=1'b0; for (genvar i=1;i<=4;i++) if (i<=2) assign c2[i]=q1[2*i-1]|b[2*i-2]; else assign c2[i]=c2[i-2]&b[i-1];
 always_comb begin y0 = (b + b); if (c1[4]) y0 = y0 + (q1 ^ c0[4:1]); else if ((c0[3:0] > b)) y0[2] = c0[1]; end
 always_comb begin y1 = '0; if (^c2) for (int i=0;i<4;i++) if (c2[i]) y1[3-i] = a[i]; end
 always_comb begin pk = {(q1 + q0),c0[3:0],(q1 + d),(b ^ c0[4:1])}; if (k[2]) pk[k[1:0]] = c2[3:0]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (((q1 ^ c2[4:1]) > (b ^ c2[4:1]))) q0 <= c0[3:0]; if ((c2[3:0] > a)) q1 <= fa(q1,(b + a)); else if (c0[4]) q1[1] <= ((a ^ c2[4:1]) > (b ^ c1[4:1])); end
 always_ff @(posedge clk) begin if (c1[4]) mm[c1[2:1]] <= c0[3:0]; if (c2[1]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [3:0] v; v = b; case ({(c0[3:0] > (q1 + q1)),k[2]}) 2'b01: v = c1[3:0]; 2'b10: v = fa(c2[3:0],c1[3:0]); default: ; endcase y2 <= v; end assign f = {c2[3],c0[4],((a + b) > b),c0[4],c2[4],k[2],^c0,^c1}; endmodule
