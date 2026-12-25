module g_case_gen(input clk, input [7:0] a, output [7:0] y);
  genvar i; generate for (i = 0; i < 8; i = i + 1) case (i % 3) 0: assign y[i] = a[i]; 1: assign y[i] = ~a[i-1]; default: begin : d localparam J = i - 2; assign y[i] = a[J] ^ a[i]; end endcase endgenerate
endmodule
