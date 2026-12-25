// the same, but the first value of sel has no branch: a write of st decides how long it stays
module first_value(input clk, input [7:0] d, output reg [7:0] q);
  reg [1:0] sel = 3; reg [3:0] st = 0; reg [7:0] w;
  always @* (* full_case *) case (sel) 0: w = d; 1: w = ~d; 2: w = 8'h55; endcase
  always @(posedge clk) begin st <= st + d[3:0]; q <= w; if (st[0]) sel <= 0; else if (st[1]) sel <= 1; end
endmodule
