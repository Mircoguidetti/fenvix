module ag5_if_else(input clk, input rst, input en, input [7:0] a, output reg [7:0] q, output reg [7:0] p);
  reg [7:0] t;
  always @(posedge clk or posedge rst) if (rst) begin q <= 0; p <= 0; end else begin t = a ^ 8'h5A; if (en) q <= t; else if (a[0]) q <= 8'd1; p <= a; end
endmodule
