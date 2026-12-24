//C clk=2
module g5_842(input clk, input rst_n, input a, input b, input [2:0] d, output [10:0] o);
 reg s0 = 0;
 wire s1;
 reg [1:0] s2 = 2;
 reg [2:0] s3;
 reg s4;
 wire [2:0] s5;
 always @(posedge clk) s0 <= (s5[0] == b);
 always @(negedge s1) begin s3 = s2; s3 = s3; end
 assign s5 = a | s4;
 assign s1 = ~a;
 always @(posedge s3[0] or negedge rst_n) if (!rst_n) s4 = 1; else s4 = (s3[1] | d[2]);
 always @(negedge s0 or posedge s1) if (s1) s2 <= 1; else if (s4) s2 <= s5; else s2 <= {s3[0], s2[1]};
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
