module el2(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
typedef struct packed {logic [3:0] h; logic [3:0] l;} s_t; localparam s_t S = '{h: 4'd3, l: '1}; localparam s_t R = '1; always @(posedge clk) q <= d + S.l + R.h + S;
endmodule
