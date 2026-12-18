// Controesempio alla regola: R (= s) su clk esterno, reset asincrono da una porta (arst), non parte attivo, scritto solo con <=
module rs(input clk, input arst, input [7:0] d, output [7:0] x_o, output [7:0] y_o, output r_o);
  reg       s = 1'b0;
  reg [7:0] x = 8'd0;
  reg [7:0] y = 8'd0;
  always @(posedge clk or posedge arst)
    if (arst) s <= 1'b0; else s <= d[0];
  always @(posedge clk or posedge s)
    if (s) x <= 8'd5; else x <= x + d;
  always @(posedge clk) y <= x;
  assign x_o = x; assign y_o = y; assign r_o = s;
endmodule
