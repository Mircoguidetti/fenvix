// a full 4 x 4: nothing can go out, everything is a power of 2 but the structure
typedef struct packed { logic v; logic [3:0] tag; } line_t;
module f1f(input logic clk, fill, input logic [1:0] way, input logic [1:0] set, input logic [3:0] tag, output line_t [3:0][3:0] t);
  always_ff @(posedge clk) if (fill) begin t[way][set].v <= 1'b1; t[way][set].tag <= tag; end
endmodule
