// registro del reset r2 scritto solo con '<=' (rispetta la regola); a monte r1 scritto con '=' e letto da r2
// passando da un blocco always @* (ne' filo/assign ne' lista di sensibilita')
module rs(input clk, input arst, input [7:0] d, output [7:0] x_o, output [7:0] y_o, output r_o);
  reg       r1 = 1'b0, r2 = 1'b0;
  reg       w;
  reg [7:0] x  = 8'd0;
  reg [7:0] y  = 8'd0;
  always @(posedge clk) r1 = arst;
  always @* w = r1;
  always @(posedge clk) r2 <= w;
  always @(posedge clk or posedge r2)
    if (r2) x <= 8'd5; else x <= x + d;
  always @(posedge clk) y <= x;
  assign x_o = x; assign y_o = y; assign r_o = r2;
endmodule
