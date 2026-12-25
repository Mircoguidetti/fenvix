module t(input logic clk, rst_n, input logic [7:0] a, b, d, input logic [2:0] k, output logic [7:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [7:0] fa(input logic [7:0] x, input logic [7:0] y); logic [7:0] t; t = x & y; for (int i=0;i<4;i++) t[i] = t[i] ^ x[7-i]; return t; endfunction
 logic [7:0] q0, q1; logic [7:0] mm [4]; logic [3:0][7:0] pk;
 wire [8:0] c0;
 assign c0[0]=^a; for (genvar i=1;i<=8;i++) begin : g0 wire z; assign z=c0[i-1]?a[i-1]:d[i-1]; assign c0[i]=z^k[i%3]; end
 wire [8:0] c1;
 assign c1[8]=1'b0; for (genvar i=7;i>=0;i--) assign c1[i]=c1[i+1]^d[i];
 wire [8:0] c2;
 assign c2[0]=1'b0; for (genvar i=1;i<=8;i++) if (i<=4) assign c2[i]=c0[2*i-1]|a[2*i-2]; else assign c2[i]=c2[i-4]&a[i-1];
 wire [8:0] c3;
 assign c3[8]=1'b0; for (genvar i=7;i>=0;i--) assign c3[i]=c3[i+1]^d[i];
 always_comb begin y0 = (a ^ c3[8:1]); case ({^c3,^c1}) 2'b01: y0 = (b + a); 2'b10: y0 = fa((a ^ c1[8:1]),d); default: ; endcase end
 always_comb begin y1 = '0; if (c0[3]) for (int i=0;i<8;i++) if (c0[i]) y1[7-i] = b[i]; end
 always_comb begin pk = {(q1 + d),c3[7:0],(a ^ c1[8:1]),(b + q1)}; if (^c0) pk[k[1:0]] = (d ^ c0[8:1]); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (c1[8]) q0 <= c0[7:0]; if (c1[8]) q1 <= fa(q1,a); else if (k[2]) q1[3] <= (d > d); end
 always_ff @(posedge clk) begin if (((q1 + q1) > (b + q1))) mm[c1[2:1]] <= c1[7:0]; if (k[2]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [7:0] v; v = (b + q1); if (c0[7]) v = fa(v, q0); y2 <= v; end assign f = {(b > a),c1[0],((a + a) > (d + q0)),k[2],c0[7],c3[8],c1[8],(b > c3[7:0])}; endmodule
