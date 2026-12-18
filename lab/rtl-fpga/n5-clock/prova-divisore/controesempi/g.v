// Controesempio: reset asincrono di w preso direttamente dal registro x (che ha a sua volta reset asincrono da r2).
module g(input clk, input arst, input [7:0] d, output r_o, output x_o, output [7:0] w_o);
  reg r1 = 1'b0, r2 = 1'b0;
  reg x = 1'b0;
  reg [7:0] w = 8'd0;
  always @(posedge clk) begin r1 <= arst; r2 <= r1; end
  always @(posedge clk or posedge r2) if (r2) x <= 1'b0; else x <= d[0];
  always @(posedge clk or posedge x)  if (x)  w <= 8'd9; else w <= w + d;
  assign r_o = r2; assign x_o = x; assign w_o = w;
endmodule
