// the same with the row looked at first: nothing can go out
typedef struct packed { logic v; logic [8:0] tag; } line_t;
module f1e(input logic clk, rst_n, fill, input logic [1:0] way, input logic [2:0] set, input logic [8:0] tag, output line_t [2:0][7:0] t);
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) t <= '0;
    else if (fill && way != 2'd3) begin t[way][set].v <= 1'b1; t[way][set].tag <= tag; end
endmodule
