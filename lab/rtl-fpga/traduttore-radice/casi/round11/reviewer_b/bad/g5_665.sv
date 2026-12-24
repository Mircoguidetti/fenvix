//C clk=2
module g5_665(input clk, input rst_n, input a, input b, input [2:0] d, output [16:0] o);
 reg [2:0] s0;
 reg s1;
 reg [1:0] s2 = 1;
 reg [2:0] s3 = 7;
 reg [1:0] s4;
 wire [2:0] s5;
 reg s6;
 reg [1:0] s7;
 always @* if (~clk & a) s7 = {~b, rst_n};
 always @(negedge clk or negedge rst_n) if (!rst_n) s3 = 3; else s3 = s3 + 1;
 always @(posedge clk) if (a) s0 = s0 + 1;
 assign s5 = {3{clk ^ a}};
 always @(posedge s5[0]) if (s6) s1 <= ~s1; else s1 <= s6;
 always @(posedge clk) begin s6 <= ~s6; s6 <= (~s5[1] == a); end
 always @* if (~clk) s4 = s1 | a;
 always @(posedge clk) if (s0[2]) s2 = d;
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7};
endmodule
