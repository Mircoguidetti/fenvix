module t_gf(input clk, input [7:0] a, output reg [7:0] y = 0);
  reg [3:0] st = 0; reg [3:0] nx = 0; reg q; initial q = 1; always @(st or q) case (st) 0: nx = 4 + q; 4: nx = 5; default: nx = 0; endcase always @(posedge clk) begin st <= nx; y <= st; end
endmodule
