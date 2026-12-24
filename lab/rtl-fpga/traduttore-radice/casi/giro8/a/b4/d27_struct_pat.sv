module d27_struct_pat(input clk, input [7:0] a, output reg [7:0] q); typedef struct packed { logic [2:0] op; logic [4:0] im; } s_t; s_t s; assign s = '{op: a[2:0], im: a[7:3]}; always_ff @(posedge clk) q <= s;
endmodule
