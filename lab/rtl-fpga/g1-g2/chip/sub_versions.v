// Elaborated versions of the same sub-module: with different instances (sv_mid), or the same ones with another width
// (sv_reg), or chosen by the step of a loop. The wrapper has the same instances in each version, and a bench bind with
// no connection runs in the chip's order: Verilator runs the bound instances version by version.
module sv_leaf(input clk, input [7:0] a, output reg [7:0] y);
  initial y = 0;
  always @(posedge clk) y <= a;
endmodule
module sv_reg #(parameter W = 8) (input clk, input [W-1:0] a, output reg [W-1:0] y);
  initial y = 0;
  always @(posedge clk) y <= a;
endmodule
module sv_mid #(parameter G = 0) (input clk, input [7:0] a);
  if (G > 1) begin : two
    wire [7:0] t;
    sv_leaf u1(.clk(clk), .a(a), .y(t));
    sv_leaf u2 [G:1] (.clk(clk), .a(t), .y());
  end else begin : one
    sv_leaf u1(.clk(clk), .a(a), .y());
  end
endmodule
module sv(input clk, input [7:0] d, output reg [7:0] q);
  wire [7:0] y1, y3; wire [3:0] y2;
  sv_reg #(.W(8)) u_rx(.clk(clk), .a(d), .y(y1));
  sv_reg #(.W(4)) u_ctl(.clk(clk), .a(d[3:0]), .y(y2));
  sv_reg #(.W(8)) u_tx(.clk(clk), .a(y1), .y(y3));
  sv_mid #(.G(0)) m0(.clk(clk), .a(d));
  sv_mid #(.G(2)) m2(.clk(clk), .a(d));
  genvar i;
  generate for (i = 0; i < 4; i = i + 1) begin : g
    if (i == 1) begin : odd sv_mid #(.G(i + 2)) m(.clk(clk), .a(d)); end
    else begin : other sv_reg #(.W(i + 1)) r(.clk(clk), .a(d[i:0]), .y()); end
  end endgenerate
  initial q = 0;
  always @(posedge clk) q <= q + y3 + {4'd0, y2};
endmodule
