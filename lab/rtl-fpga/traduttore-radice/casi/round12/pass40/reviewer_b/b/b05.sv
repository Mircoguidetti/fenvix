// clock gate with latch, scan mux, dft
module cg(input clk, en, te, output gclk); reg l; always @(clk or en or te) if (!clk) l = en|te; assign gclk = clk & l; endmodule
module sff(input ck, rn, d, si, se, output reg q); always @(posedge ck or negedge rn) if (!rn) q<=0; else q <= se?si:d; endmodule
module b05(input clk, rst_n, input en, te, se, si, input [7:0] d, input [1:0] op, output [7:0] q, output so, output logic [7:0] acc);
 wire g1,g2; cg c1(clk,en,te,g1); cg c2(clk,en&op[0],te|se,g2); wire [8:0] ch; assign ch[0]=si; assign so=ch[8];
 for (genvar i=0;i<8;i++) begin:S sff f(g1,rst_n,d[i]^acc[i],ch[i],se,ch[i+1]); end assign q=ch[8:1];
 always_ff @(posedge g2 or negedge rst_n) if(!rst_n) acc<='0; else unique case(op) 2'd1: acc<=acc+q; 2'd3: acc<=acc^{q[0+:4],q[7-:4]}; default: acc<=acc; endcase
endmodule
