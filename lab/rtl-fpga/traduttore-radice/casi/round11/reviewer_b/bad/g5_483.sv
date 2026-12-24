//C clk=2,clk2=6@1
module g5_483(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [9:0] o);
 reg s0;
 reg [1:0] s1 = 2;
 reg [1:0] s2;
 reg [1:0] s3;
 reg s4;
 wire s5;
 reg s6 = 0;
 always @(posedge clk) begin s1 = a ^ rst_n; s1 = s4 - b; end
 always @(s1) s4 = s1[1];
 always @(negedge clk) if (s5) s0 = ~s0; else s0 = ~s3[1];
 always @(posedge s2[1] or negedge rst_n) if (!rst_n) s6 <= 0; else s6 <= ~s6;
 always @* if (clk) s3 = d;
 assign s5 = {1{clk2 | ~d[1]}};
 always @(posedge clk) s2 <= {s4, rst_n};
 assign o = {s0, s1, s2, s3, s4, s5, s6};
endmodule
