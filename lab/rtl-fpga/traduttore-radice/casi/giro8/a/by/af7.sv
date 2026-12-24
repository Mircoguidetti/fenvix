module af7(input clk, input rst, input [3:0] b, input u, input t, output reg [7:0] q1, output reg [1:0] q2);
  reg t0; reg uu; always @* uu = u;
  always @(posedge clk or posedge rst) if (rst) begin q1 <= 8'd202; q2 <= 3; end else begin t0 = ~t; if (t0) q1[4:1] <= b; if (uu) q1 <= 8'd1; q2 <= t; end
endmodule
