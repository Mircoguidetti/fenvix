//C clk=2
module g5_1055(input clk, input rst_n, input a, input b, input [2:0] d, output [14:0] o);
 reg [2:0] s0;
 wire [1:0] s1;
 wire [1:0] s2;
 reg s3;
 wire [1:0] s4;
 reg s5 = 0;
 reg s6;
 reg [1:0] s7;
 wire s8;
 always @* if (clk) s3 = (~rst_n && d[0]);
 always @(posedge s0[0] or negedge rst_n) if (!rst_n) s6 <= b; else s6 <= s4[1];
 assign s8 = ~s3;
 always @(posedge s1[1]) if ((s7[0] && ~rst_n)) s7 = s7 + 1; always @(posedge s1[1]) if ((s7[0] == ~s1[0])) s7 = {~s5, a};
 assign s4 = {2{clk & rst_n}};
 always @(posedge s5) if (!s6) s0 <= 0; else s0 <= s0 + 1;
 always @(posedge s7[1]) if (s3) s5 = ~s7[1];
 assign s2 = {2{clk | b}};
 assign s1 = {d[2], b};
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7, s8};
endmodule
