// Chip di prova di N5 (T6): 3 clock, salita e discesa, memoria scritta in un dominio e letta in un altro,
// reset asincrono attivo alto e attivo basso (forma negedge porta), registro con valore iniziale e reset attivo basso.
module tre(input clka, input clkb, input clkc, input rst, input rst_n, input [7:0] x, input [1:0] sel,
           output [7:0] ya, output [7:0] yb, output [7:0] yc, output [7:0] yd);
  reg [7:0] a, b, c, d;
  reg [7:0] e = 8'd9;
  reg [7:0] m [0:3];
  reg [1:0] ia;
  always @(posedge clka) begin
    a <= a + x;
    m[sel] <= a ^ x;
    ia <= sel;
  end
  always @(posedge clkb or negedge rst_n)
    if (!rst_n) b <= 8'd5; else b <= b + {6'd0, sel} + a[7:0];
  always @(negedge clkb or posedge rst)
    if (rst) c <= 8'd1; else c <= c ^ m[ia];
  always @(posedge clkc) d <= m[b[1:0]] + c;
  always @(negedge clkc or negedge rst_n)
    if (!rst_n) e <= 8'd2; else e <= e + d + 8'd1;
  assign ya = a ^ e; assign yb = b; assign yc = c; assign yd = d;
endmodule
