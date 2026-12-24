//C clk=2
module g5_704(input clk, input rst_n, input a, input b, input [2:0] d, output [15:0] o);
 reg [1:0] s0;
 reg s1;
 reg [2:0] s2;
 wire [1:0] s3;
 wire s4;
 reg [1:0] s5;
 reg [2:0] s6;
 reg s7 = 0;
 wire s8;
 always @* if (~clk) s6 = s5;
 always @(posedge clk) if (~s8) s0 = s0 + 1; always @(posedge clk) if ((s4 | s0[0])) s0 = a - s6;
 assign s3 = {d[0], s2[0]};
 always @* if (clk) s2 = d + rst_n;
 assign s4 = {1{clk ^ rst_n}};
 always @* if (s0[1]) s1 = d[2];
 assign s8 = (s0[1] ^ rst_n);
 always @* if (~clk & s3[1]) s5 = {s4, rst_n};
 always @(posedge s8 or negedge rst_n) if (!rst_n) s7 <= ~s0[0]; else s7 <= s4;
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7, s8};
endmodule
