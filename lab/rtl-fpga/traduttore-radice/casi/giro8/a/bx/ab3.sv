module ab3(input clk, input [7:0] a, input signed [0:0] c, input [12:0] d, output reg [19:0] q1, output reg [8:0] q2);
  reg [11:0] u1; always @* u1 = c - d;
  always @(posedge clk) begin if (u1) q1 <= q1 + 20'd1; q2 <= (c >= a[7:4]); end
endmodule
