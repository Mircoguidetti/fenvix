module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 var logic [7:0] x; wire logic [7:0] y = d ^ e; assign x = y; always_ff @(posedge clk) begin q <= x; r <= y; end
endmodule
