module struct_reg(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  typedef struct packed {logic signed [3:0] x; logic [3:0] y;} s_t; s_t s; always @(posedge clk) begin s.x <= c; if (a) s.y <= d; q <= s; end
endmodule

