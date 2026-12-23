module q(input clk, input [3:0] d, input [1:0] s, output reg [3:0] o, output [3:0] o2);
  reg [3:0] r;
  always @* case (s) 0: o = d; 1: o = ~d; 2: o = 4'b1x0x; default: o = 4'bx; endcase
  always @(posedge clk) if (s==3) r <= 4'bx1x1; else r <= d;
  assign o2 = r;
endmodule
