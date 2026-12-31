// everything is looked at before: nothing goes out. 6 sets, 3 ways
typedef struct packed { logic v; logic [3:0] tag; } w_t;
module f2a(input logic clk, fill, input logic [2:0] set, input logic [1:0] way, input logic [3:0] tag, output w_t [5:0][2:0] t);
  always_ff @(posedge clk) if (fill && set < 6 && way < 3) begin t[set][way].v <= 1'b1; t[set][way].tag <= tag; end
endmodule
