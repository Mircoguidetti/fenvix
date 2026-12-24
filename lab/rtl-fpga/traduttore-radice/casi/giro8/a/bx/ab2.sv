module ab2(input clk, input [7:0] a, input [3:0] b, input signed [0:0] c, input [12:0] d, input t0, output reg [19:0] q1, output reg [8:0] q2);
  reg [11:0] u1; always @* u1 = c - d;
  always @(posedge clk) begin if (t0) q1[4:1] <= b; if (u1) q1 <= 20'd1; q2 <= (c >= a[7:4]); end
endmodule
