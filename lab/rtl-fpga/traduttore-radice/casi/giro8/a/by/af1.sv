module af1(input clk, input rst, input [3:0] b, input [3:0] d, input t, output reg [7:0] q1, output reg [1:0] q2);
  reg t0; reg [3:0] u1; always @* u1 = d;
  always @(posedge clk or posedge rst) if (rst) begin q1 <= 8'd202; q2 <= 3; end else begin t0 = ~t; if (t0) q1[4:1] <= b; if (u1) q1 <= 8'd1; q2 <= t; end
endmodule
