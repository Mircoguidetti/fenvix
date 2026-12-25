module t_gd(input clk, input [7:0] a, output reg [7:0] y = 0);
  reg [3:0] st = 0, nx = 0; always @* case (st) 0: nx = 4; 4: nx = a[0] ? 5 : 4; default: nx = 0; endcase always @(posedge clk) begin st <= nx; y <= st; end
endmodule
