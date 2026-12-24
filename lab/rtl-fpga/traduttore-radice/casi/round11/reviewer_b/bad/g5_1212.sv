//C clk=2
module g5_1212(input clk, input rst_n, input a, input b, input [2:0] d, output [9:0] o);
 reg [1:0] s0 = 1;
 wire [1:0] s1;
 wire [2:0] s2;
 reg s3;
 wire [1:0] s4;
 always @(posedge clk iff s2[1]) if (s1[1]) s3 <= b;
 assign s4 = s0 - s1;
 assign s2 = {~a, b, b};
 assign s1 = s0;
 always @(posedge clk) s0 = s0 + 1;
 assign o = {s0, s1, s2, s3, s4};
endmodule
