module b09(input clk, input signed [7:0] a, b, input [1:0] m, output logic signed [8:0] y); // min max clamp chain with macros
`define MIN(x, y) ((x) < (y) ? (x) : (y))
`define MAX(x, y) ((x) > (y) ? (x) : (y))
always_ff @(posedge clk) case (m) 0: y <= `MIN(a, b); 1: y <= `MAX(a, -b); 2: y <= `MAX(`MIN(a, 100), -100); default: y <= `MIN(a + b, 9'sd50); endcase endmodule
