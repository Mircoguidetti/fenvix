//C clk=2
module g5_557(input clk, input rst_n, input a, input b, input [2:0] d, output [12:0] o);
 reg s0 = 0;
 wire s1;
 reg s2;
 reg [2:0] s3;
 reg [1:0] s4;
 reg s5;
 reg s6 = 0;
 wire [2:0] s7;
 always @(d) s2 = (rst_n & ~rst_n);
 assign s7 = s4;
 assign s1 = d[2];
 always @* if (~clk) s3 = d;
 always @(posedge clk) begin s5 = ~s5; s5 = (s5 & ~d[2]); end
 always @(negedge s3[1] or posedge s0) if (s0) s4 = 2; else s4 = s4 + 1; always @(negedge s3[1]) if (s7[1]) s4 = {~s1, ~s7[0]};
 always @(posedge clk or negedge rst_n) if (!rst_n) s0 = 1; else if (~s1) s0 = s5;
 always @(posedge clk) s6 <= ~s6;
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7};
endmodule
