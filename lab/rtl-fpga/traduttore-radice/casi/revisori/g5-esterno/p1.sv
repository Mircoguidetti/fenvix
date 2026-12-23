module q(input clk, input rst, input en, input [2:0] i, input d, input [3:0] x, input [1:0] y,
  output reg [7:0] a, output reg [7:0] b, output reg [7:0] c, output reg [7:0] e);
 initial a = 0;
 always @(posedge clk) a[i] <= d;
 always @(posedge clk) if (en) b[i +: 4] <= x;
 // due blocchi, pezzi sovrapposti
 always @(posedge clk) if (en) c[3:0] <= x;
 always @(posedge clk) if (d) c[4:3] <= y;
 // due blocchi sullo stesso registro
 always @(posedge clk) if (en) e <= {x,x};
 always @(posedge clk) if (d) e <= {6'd1,y};
endmodule
