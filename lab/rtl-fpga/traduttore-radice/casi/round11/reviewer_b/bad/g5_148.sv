//C clk=2
module g5_148(input clk, input rst_n, input a, input b, input [2:0] d, output [10:0] o);
 reg s0 = 1;
 reg s1 = 0;
 reg [2:0] s2;
 reg [2:0] s3;
 reg [1:0] s4;
 wire s5;
 always @(negedge s0 or negedge s1) if (!s1) s1 <= 1; else if ((~d[0] & s4[0])) s1 <= ~rst_n; else s1 <= s3[1];
 always @* if ((rst_n && a)) s2 = d + b;
 assign s5 = (~s4[1] == s2[1]);
 always @(negedge clk) begin s3 = s3 + 1; s3 = s2; end
 always @(posedge s3[0] or negedge s1) if (!s1) s4 <= 3; else s4 <= {s2[1], s4[1]};
 always @(negedge s0 or posedge s0) if (s0) s0 <= 0; else s0 <= ~s0;
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
