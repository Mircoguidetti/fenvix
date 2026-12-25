// only constants with a branch enter sel, but CIRCT makes two of them one `concat`: no proof, so st too cannot be written
module constants(input clk, input rst, input [7:0] d, output reg [7:0] q);
  reg [1:0] sel; reg [3:0] st; reg [7:0] w;
  always @* (* full_case *) case (sel) 0: w = d; 1: w = ~d; 2: w = 8'h55; endcase
  always @(posedge clk) if (rst) begin st <= 0; sel <= 0; q <= 0; end
  else begin st <= st + d[3:0]; q <= w; if (st[0]) begin if (d[4]) sel <= 1; end else if (d[5]) sel <= 2; end
endmodule
