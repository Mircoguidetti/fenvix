// cache state: 3 ways, 5 sets, a structure for each line
typedef struct packed { logic v; logic d; logic [5:0] tag; } line_t;
module c02(input logic clk, rst_n, input logic fill, wr, input logic [2:0] set, input logic [1:0] way, input logic [5:0] tag, output line_t [4:0][2:0] t);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) t <= '0;
    else if (set < 5 && way < 3) begin if (fill) begin t[set][way].v <= 1'b1; t[set][way].d <= 1'b0; t[set][way].tag <= tag; end else if (wr) t[set][way].d <= 1'b1; end
endmodule
