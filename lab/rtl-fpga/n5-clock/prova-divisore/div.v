// Prova N5 (passo 1): clock generato dentro il chip da un registro (divisore per 2).
// b e c stanno sul clock diviso; leggono un registro del dominio veloce (a) e un ingresso (d).
module div(input clk, input [7:0] d, output [7:0] a_o, output [7:0] b_o, output [7:0] c_o, output div_o);
  reg       dv = 1'b0;
  reg [7:0] a  = 8'd0;
  reg [7:0] b  = 8'd0;
  reg [7:0] c  = 8'd0;
  always @(posedge clk) begin
    dv <= ~dv;
    a  <= a + d;
  end
  always @(posedge dv) begin
    b <= a;
    c <= d;
  end
  assign a_o = a; assign b_o = b; assign c_o = c; assign div_o = dv;
endmodule
