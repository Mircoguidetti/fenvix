//C clk=2 rst_n,set
module setrst(input clk, input rst_n, input set, input d, input [3:0] a, output reg q, output reg [3:0] c);
  always @(posedge clk or negedge rst_n or posedge set) if (!rst_n) q <= 0; else if (set) q <= 1; else q <= d;
  always @(posedge clk or negedge rst_n) if (~rst_n) c <= 4'd0; else if (set) c <= a; else c <= c + 1'b1;
endmodule
