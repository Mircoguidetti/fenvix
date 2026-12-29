module p4(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
task step(input [7:0] z); begin if (32'(x) * y == 32'h9c41) q <= z; else q <= q + z; r <= r - z; end endtask always @(posedge clk) if (rst) begin q <= 0; r <= 0; end else step(a);
endmodule
