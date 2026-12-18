// r2 scritto con '=' in un blocco suo; il reset di x passa da un filo (rr = r2)
module rs(input clk, input arst, input [7:0] d, output [7:0] x_o, output [7:0] y_o, output r_o);
  reg       r1 = 1'b0, r2 = 1'b0;
  reg [7:0] x  = 8'd0;
  reg [7:0] y  = 8'd0;
  wire      rr = r2;
  always @(posedge clk) r1 <= arst;
  always @(posedge clk) r2 = r1;
  always @(posedge clk or posedge rr)
    if (rr) x <= 8'd5; else x <= x + d;
  always @(posedge clk) y <= x;
  assign x_o = x; assign y_o = y; assign r_o = r2;
endmodule
