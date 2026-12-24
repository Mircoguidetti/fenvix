//C clk=2
module g5_780(input clk, input rst_n, input a, input b, input [2:0] d, output [11:0] o);
 reg [1:0] s0 = 2;
 wire [1:0] s1;
 wire s2;
 reg [2:0] s3 = 3;
 reg [1:0] s4 = 3;
 reg s5 = 0;
 reg s6;
 assign s2 = ~rst_n;
 always @(posedge clk) if (!s2) s6 <= 0; else s6 <= a;
 always @(posedge clk or negedge rst_n) if (!rst_n) s3 <= 6; else s3 <= s6 - b;
 always @(posedge clk) s4 <= s4; always @(posedge clk) if ((d[2] & s1[1])) s4 <= d;
 always @(posedge clk) s0 = s0;
 assign s1 = s0;
 always @(posedge s0[1]) if (!s5) s5 = 0; else s5 = rst_n;
 assign o = {s0, s1, s2, s3, s4, s5, s6};
endmodule
