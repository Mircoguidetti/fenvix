//C clk=2
module g5_1118(input clk, input rst_n, input a, input b, input [2:0] d, output [9:0] o);
 reg s0 = 0;
 reg s1 = 1;
 reg s2;
 reg s3;
 reg [1:0] s4;
 reg [1:0] s5;
 reg s6;
 reg s7 = 1;
 always @(posedge clk iff ~rst_n) if (s1) s7 = ~s7;
 always @(s3) s4 = {s3, s3};
 always @(posedge clk) begin if ((b == ~s7)) s0 = ~b; else s0 = (s3 & s2); s0 = ~s2; end
 always @(negedge clk) if ((~s3 | d[1])) s2 = ~s2; else s2 = s4[1];
 always @(s0 or d) s3 = s0;
 always @(b or s4) s5 = b | s4;
 always @(negedge clk) if (!s3) s6 = 0; else if ((s7 && a)) s6 = ~s6;
 always @(posedge clk) if (s2) s1 <= (s4[1] ^ rst_n);
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7};
endmodule
