module tristate_reset_u(input clk, input a, output reg [15:0] q4); 
  always @(posedge clk) case (a) 1'b0: q4 <= 5; default: q4 <= 16'b1xxx0x11x0101xz1; endcase
endmodule
module tristate_reset(input clk, input rst_n, input a, output [15:0] o, output reg div);
  reg half = 0; always @(posedge clk) half <= ~half;
  tristate_reset_u u0(.clk(half), .a(a), .q4(o));
  always @(posedge clk or negedge o[3]) if (!o[3]) div <= 0; else div <= ~div;
endmodule
