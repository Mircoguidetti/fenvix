//C clk=2,clk2=4@1,clk3=8@3
module g8_680(input clk, input clk2, input clk3, input rst_n, input a, input b, input [2:0] d, output [12:0] o);
 reg [2:0] s0;
 reg s1 = 1;
 reg [2:0] s2 = 0;
 reg [2:0] s3;
 wire s4;
 reg [1:0] s5;
 always @(posedge clk3 or negedge rst_n) if (!rst_n) s5 <= {s2[2], rst_n}; else s5 <= s5 + 1;
 always @(posedge clk) if ((s2[2] == d[0])) s0 <= s0 + 1;
 always @(edge s0[2] iff (b == s1)) s2 = a | s1;
 always @(posedge s0[2] or negedge rst_n) if (!rst_n) s1 = 0; else s1 = ~s1;
 assign s4 = s2[2];
 always @* if (~clk & s1) s3 = {s1, s2[1], s2[1]};
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
