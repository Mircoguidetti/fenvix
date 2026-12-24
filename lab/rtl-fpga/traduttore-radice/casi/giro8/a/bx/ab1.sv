module ab1(input clk, input rst, input [7:0] a, input [3:0] b, input signed [0:0] c, input [12:0] d, input [2:0] i, output reg [19:0] q1, output reg [8:0] q2);
  reg [7:0] t0; reg [11:0] u1; always @* u1 = c - d;
  always @(posedge clk or posedge rst) if (rst) begin q1 <= 673994; q2 <= 3; end else begin t0 = (i != 4'd7); if (t0) q1[4:1] <= b; if (u1) q1 <= 20'd1; q2 <= (c >= a[7:4]); end
endmodule
