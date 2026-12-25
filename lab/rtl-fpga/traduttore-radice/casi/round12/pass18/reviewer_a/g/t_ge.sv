module t_ge(input clk, input [7:0] a, output reg [7:0] y = 0);
  reg [3:0] st, nx; initial begin st = 0; nx = 0; end always @(st) case (st) 0: nx = 4; 4: nx = 5; default: nx = 0; endcase always @(posedge clk) begin st <= nx; y <= st; end
endmodule
