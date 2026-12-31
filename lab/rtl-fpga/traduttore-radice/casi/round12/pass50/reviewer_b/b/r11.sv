// loops: weights loaded a row at a time, struct with fields after a vector
typedef struct packed { logic v; logic [3:0] tag; logic [2:0] st; } way_t;
module r11(input logic clk, rst_n, input logic we, input logic [2:0] set, input logic [1:0] way, input logic [3:0] tag, output way_t [5:0][2:0] t);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) t <= '0; else if (we && set < 6 && way < 3) begin t[set][way].v <= 1'b1; t[set][way].tag <= tag; t[set][way].st <= 3'd1; end
endmodule
