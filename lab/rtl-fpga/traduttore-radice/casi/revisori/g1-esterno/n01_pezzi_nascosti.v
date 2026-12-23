// come x_init_pezzi (forma 15), ma h si vede in uscita solo con una chiave di 16 bit
module q(input clk, input we, input [15:0] a, output reg [3:0] o);
  reg [3:0] h = 4'd6;
  always @(posedge clk) if (we & a[15:8] == 8'hC3) h[1:0] <= a[1:0];
  always @(posedge clk) if (we & a[15:8] == 8'hC3) h[3:2] <= a[3:2];
  always @(posedge clk) o <= (a == 16'hBEEF) ? h : 4'd0;
endmodule
