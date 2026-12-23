module struct_function(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  typedef struct packed {logic [3:0] x, y;} t_t; function automatic t_t f(input t_t v); f.x = v.y; f.y = v.x + 1; endfunction always @(posedge clk) q <= f(d);
endmodule

