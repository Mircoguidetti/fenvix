module ag6_case(input clk, input rst, input [1:0] s, input [7:0] a, output reg [7:0] q, output reg [7:0] p);
  reg [7:0] t;
  always @(posedge clk or posedge rst) if (rst) begin q <= 0; p <= 0; end else begin t = a + 8'd3; case (s) 2'd0: q <= t; 2'd1: q <= a; endcase p <= t; end
endmodule
