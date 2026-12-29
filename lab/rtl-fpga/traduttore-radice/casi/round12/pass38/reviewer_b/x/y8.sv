module y8(input clk, input rst, input v, input [15:0] x, y, input [7:0] a, output logic [7:0] n);
 // a counter: ++ and then <= in the same process
 always_ff @(posedge clk) if (rst) n <= 0; else begin if (v) n++; if (32'(x) * y == 32'h9c41) n <= n + a; end
endmodule
