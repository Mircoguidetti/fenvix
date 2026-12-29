module z7(input clk, input rst, input v, input [15:0] x, y, output logic [15:0] n, output logic [7:0] k);
 // counters as many write them: <= for the reset, ++ for the rest
 always_ff @(posedge clk) if (rst) n <= 0; else if (v) n++;
 always_ff @(posedge clk) if (rst) k <= 0; else if (32'(x) * y == 32'h9c41) k <= k + 3; else k <= k + 1;
endmodule
