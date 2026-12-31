// lines of a small cache: 3 ways of 8 sets, one structure each
typedef struct packed { logic v; logic [8:0] tag; } line_t;
module f1a(input logic clk, rst_n, fill, inv, input logic [1:0] way, input logic [2:0] set, input logic [8:0] tag, output line_t [2:0][7:0] t);
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) t <= '0;
    else if (fill) begin t[way][set].v <= 1'b1; t[way][set].tag <= tag; end
    else if (inv) t[way][set].v <= 1'b0;
endmodule
