// top=t clocks=clk=2
module t(input clk, rst_n, set_n, input [3:0] d, input en, output logic [3:0] q, r, s, output logic tog, output logic [1:0] x, output logic y, z);
 always @(posedge clk or negedge rst_n or negedge set_n) if (!rst_n) q<=0; else if (!set_n) q<=4'hf; else if (en) q<=d;
 always_ff @(posedge clk iff en or negedge rst_n) if (!rst_n) r<=0; else r<=r+d;
 wire irst = ~rst_n | (q==4'd9); always_ff @(posedge clk or posedge irst) if (irst) s<=0; else s<=s+1;
 always_ff @(posedge clk, posedge irst) if (irst) tog<=0; else tog<=~tog;
 always_ff @(negedge tog or negedge rst_n) if (!rst_n) x<=0; else x<=x+1;
 always_latch if (~clk) y<=d[0]; always_ff @(posedge clk) z<=y;
endmodule
