module t(input logic clk, rst_n, input logic [3:0] a, b, d, input logic [2:0] k, output logic [3:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [3:0] fa(input logic [3:0] x, input logic [3:0] y); logic [3:0] t; t = x - y; for (int i=0;i<2;i++) t[i] = t[i] ^ x[3-i]; return t; endfunction
 logic [3:0] q0, q1; logic [3:0] mm [4]; logic [3:0][3:0] pk;
 wire [4:0] c0;
 generate for (genvar i=0;i<=4;i++) begin : h0 if (i==0) assign c0[i]=k[1]; else assign c0[i]=q1[i-1]&q1[4-i]^c0[i-1]; end endgenerate
 wire [4:0] c1;
 assign c1[0]=^c0; for (genvar i=1;i<=4;i++) begin : g1 wire z; assign z=c1[i-1]?c0[i-1]:b[i-1]; assign c1[i]=z^k[i%3]; end
 always_comb begin y0 = c0[3:0]; case ({k[2],c1[4]}) 2'b01: y0 = c0[3:0]; 2'b10: y0 = fa((d + a),(a ^ c1[4:1])); default: ; endcase end
 always_comb begin y1 = '0; if (c1[4]) for (int i=0;i<4;i++) if (c0[i]) y1[3-i] = q0[i]; end
 always_comb begin pk = {c0[3:0],c0[3:0],(b + q1),(q0 + d)}; if (k[2]) pk[k[1:0]] = c0[3:0]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if ((q0 > a)) q0 <= c0[3:0]; if (c1[4]) q1 <= fa(q1,c1[3:0]); else if (^c0) q1[2] <= k[2]; end
 always_ff @(posedge clk) begin if (^c0) mm[c1[2:1]] <= q0; if (c1[4]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [3:0] v; v = '0; for (int i=0;i<4;i++) if (c0[i]) v = v ^ (q1 >> (i%4)); y2 <= v; end assign f = {c0[4],c1[4],c1[2],^c0,^c0,c0[2],k[2],c0[0]}; endmodule
