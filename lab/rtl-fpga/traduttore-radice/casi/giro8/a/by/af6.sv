module af6(input clk, input rst, input [3:0] b, input u, input t, output reg [7:0] q1);
  reg t0; reg [1:0] q2; always @(posedge clk or posedge rst) if (rst) begin q1 <= 8'd202; end else begin t0 = ~t; if (t0) q1[4:1] <= b; if (u) q1 <= 8'd1; end
endmodule
