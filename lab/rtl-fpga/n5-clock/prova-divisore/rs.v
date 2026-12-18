// Prova N5 (passo 1, caso 2): reset asincrono fatto da un sincronizzatore (registri del chip), non da una porta.
module rs(input clk, input arst, input [7:0] d, output [7:0] x_o, output [7:0] y_o, output r_o);
  reg       r1 = 1'b1, r2 = 1'b1;
  reg [7:0] x  = 8'd0;
  reg [7:0] y  = 8'd0;
  always @(posedge clk) begin r1 <= arst; r2 <= r1; end
  always @(posedge clk or posedge r2)
    if (r2) x <= 8'd5; else x <= x + d;
  always @(posedge clk) y <= x;
  assign x_o = x; assign y_o = y; assign r_o = r2;
endmodule
