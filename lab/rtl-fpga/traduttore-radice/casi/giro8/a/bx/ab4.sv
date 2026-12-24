module ab4(input clk, input rst, input [3:0] b, input c, input [12:0] d, input t, output reg [19:0] q1, output reg [8:0] q2);
  reg t0; reg [11:0] u1; always @* u1 = c - d;
  always @(posedge clk or posedge rst) if (rst) begin q1 <= 673994; q2 <= 3; end else begin t0 = ~t; if (t0) q1[4:1] <= b; if (u1) q1 <= 20'd1; q2 <= c; end
endmodule
