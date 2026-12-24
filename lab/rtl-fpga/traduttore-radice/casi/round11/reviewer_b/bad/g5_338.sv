//C clk=2,clk2=6@1
module g5_338(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [11:0] o);
 reg s0 = 1;
 reg [1:0] s1 = 2;
 reg [1:0] s2;
 reg s3;
 reg [2:0] s4 = 5;
 wire s5;
 wire [1:0] s6;
 always @(posedge clk2) begin s0 = ~s0; s0 = (s1[0] & s1[1]); end
 always @(negedge clk) s4 <= s4 + 1; always @(negedge clk) if (d[2]) s4 <= s5 - s5;
 assign s6 = {2{clk2 ^ d[2]}};
 always @(d or s1) s3 = ~d[2];
 assign s5 = {1{clk ^ s3}};
 always @(negedge s2[1] iff (b == ~s4[2])) if ((s6[1] ^ s4[1])) s1 <= s6 | s2;
 always @(posedge clk) s2 <= s2 + 1; always @(posedge clk) if (s2[0]) s2 <= s6;
 assign o = {s0, s1, s2, s3, s4, s5, s6};
endmodule
