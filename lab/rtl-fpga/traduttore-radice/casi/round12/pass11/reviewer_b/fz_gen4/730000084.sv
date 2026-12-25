module t(input logic clk, rst_n, input logic [7:0] a, b, d, input logic [2:0] k, output logic [7:0] y0, y1, y2, y3, output logic [7:0] f);
 function automatic logic [7:0] fa(input logic [7:0] x, input logic [7:0] y); logic [7:0] t; t = x ^ y; for (int i=0;i<4;i++) t[i] = t[i] ^ x[7-i]; return t; endfunction
 logic [7:0] q0, q1; logic [7:0] mm [4]; logic [3:0][7:0] pk;
 wire [8:0] c0;
 assign c0[0]=1'b0; for (genvar i=0;i<8;i++) assign c0[i+1]=(q1[i]&a[i])|(c0[i]&(q1[i]^a[i]));
 wire [8:0] c1;
 assign c1[0]=1'b0; for (genvar i=1;i<=8;i++) if (i<=4) assign c1[i]=c0[2*i-1]|d[2*i-2]; else assign c1[i]=c1[i-4]&d[i-1];
 always_comb begin y0 = (d + d); case ({c1[8],(b > a)}) 2'b01: y0 = c1[7:0]; 2'b10: y0 = fa((q0 ^ c1[8:1]),a); default: ; endcase end
 always_comb begin y1 = '0; if (c0[2]) for (int i=0;i<8;i++) if (c1[i]) y1[7-i] = d[i]; end
 always_comb begin pk = {c0[7:0],q1,c0[7:0],c1[7:0]}; if (k[2]) pk[k[1:0]] = c0[7:0]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q0<='0; q1<='1; end else begin if (((b ^ c1[8:1]) > (a + b))) q0 <= c1[7:0]; if (k[2]) q1 <= fa(q1,(b ^ c0[8:1])); else if (^c1) q1[4] <= ^c1; end
 always_ff @(posedge clk) begin if (c1[8]) mm[c0[2:1]] <= b; if (c0[8]) y3 <= mm[k[1:0]]; end
 always_ff @(posedge clk) begin logic [7:0] v; v = '0; for (int i=0;i<8;i++) if (c0[i]) v = v ^ (a >> (i%4)); y2 <= v; end assign f = {c1[8],(c1[7:0] > (q1 ^ c1[8:1])),c1[8],(c0[7:0] > d),(c1[7:0] > a),((d ^ c1[8:1]) > (d + a)),(c1[7:0] > c0[7:0]),c1[8]}; endmodule
