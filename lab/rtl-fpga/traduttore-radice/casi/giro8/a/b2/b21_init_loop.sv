module b21_init_loop(input clk, input a, input [3:0] d, output reg [7:0] q);
integer i; initial for (i = 0; i < 8; i = i + 1) q[i] = i[0]; always @(posedge clk) if (a) q <= {q[3:0], d};
endmodule
