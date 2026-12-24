//C clk=2
module g5_758(input clk, input rst_n, input a, input b, input [2:0] d, output [9:0] o);
 reg [1:0] s0;
 reg s1;
 wire [1:0] s2;
 wire s3;
 reg s4 = 0;
 reg s5;
 reg [1:0] s6 = 0;
 always @(rst_n or a) s5 = (~rst_n == ~rst_n);
 always @(posedge s1) s0 <= s6;
 always @(posedge s5) s1 <= ~s1;
 assign s2 = a | d;
 always @(negedge clk or negedge rst_n) if (!rst_n) s6 <= 2; else s6 <= s6 + 1;
 always @(posedge s2[0]) begin s4 = s5; s4 = s3; end always @(posedge s2[0]) if ((~a & rst_n)) s4 = (~a ^ ~s3);
 assign s3 = {1{clk | s1}};
 assign o = {s0, s1, s2, s3, s4, s5, s6};
endmodule
