//C clk=2,clk2=6@1
module g5_946(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [7:0] o);
 reg s0;
 reg s1 = 1;
 reg [2:0] s2;
 reg s3 = 0;
 wire s4;
 wire s5;
 always @* if (~clk) s2 = b + d;
 always @(negedge s5) begin s3 <= ~s3; s3 <= (s4 == d[2]); end
 always @(posedge clk2 or posedge s4) if (s4) s0 = 1; else if (s4) s0 = ~s0; else s0 = (s2[0] | s4);
 assign s4 = s1;
 always @(posedge s3) begin s1 <= rst_n; s1 <= (s1 == s0); end
 assign s5 = (s0 ^ s0);
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
