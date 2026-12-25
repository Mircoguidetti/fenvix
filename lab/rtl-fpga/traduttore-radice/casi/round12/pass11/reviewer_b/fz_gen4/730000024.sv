module t(input logic clk, rst_n, input logic [7:0] a, b, d, input logic [2:0] k, output logic [7:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [7:0] fa(input logic [7:0] x, input logic [7:0] y); logic [7:0] t; t = x ^ y; for (int i=0;i<4;i++) t[i] = t[i] ^ x[7-i]; return t; endfunction
 logic [7:0] q0, q1; logic [7:0] mm [4]; logic [3:0][7:0] pk;
 wire [8:0] c0;
 generate for (genvar i=0;i<=8;i++) begin : h0 if (i==0) assign c0[i]=k[1]; else assign c0[i]=q0[i-1]&b[8-i]^c0[i-1]; end endgenerate
 wire [8:0] c1;
 assign c1[0]=1'b0; for (genvar i=1;i<=8;i++) if (i<=4) assign c1[i]=q1[2*i-1]|q0[2*i-2]; else assign c1[i]=c1[i-4]&q0[i-1];
 wire [8:0] c2;
 generate for (genvar i=0;i<=8;i++) begin : h2 if (i==0) assign c2[i]=k[1]; else assign c2[i]=d[i-1]&q0[8-i]^c2[i-1]; end endgenerate
 wire [8:0] c3;
 generate for (genvar i=0;i<=8;i++) begin : h3 if (i==0) assign c3[i]=k[1]; else assign c3[i]=q1[i-1]&b[8-i]^c3[i-1]; end endgenerate
 always_comb begin y0 = mm[c2[1:0]] ^ pk[k[1:0]]; end
 always_comb begin y1 = '0; if (c2[6]) for (int i=0;i<8;i++) if (c2[i]) y1[7-i] = d[i]; end
 always_comb begin pk = {(q1 ^ c2[8:1]),b,c2[7:0],(d ^ c3[8:1])}; if (k[2]) pk[k[1:0]] = (b + q1); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (k[2]) q0 <= c0[7:0]; if (((b ^ c1[8:1]) > q1)) q1 <= fa(q1,(q0 ^ c3[8:1])); else if (k[2]) q1[6] <= ^c0; end
 always_ff @(posedge clk) begin if (c0[7]) mm[c0[2:1]] <= c1[7:0]; if (c2[8]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [7:0] v; v = mm[c1[1:0]] ^ pk[k[1:0]]; y2 <= v; end assign f = {c0[4],(d > c2[7:0]),k[2],k[2],c1[8],^c1,c3[0],k[2]}; endmodule
