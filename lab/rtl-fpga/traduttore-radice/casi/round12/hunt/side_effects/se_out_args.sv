module se_out_args(input clk, input [7:0] a, b, output logic [15:0] q, output logic [3:0] r);
  task automatic t(input [3:0] x, output [3:0] y, inout [7:0] z); y = x + z[3:0]; z = {z[3:0], y}; endtask
  always_ff @(posedge clk) begin t(a[3:0], q[15:12], q[7:0]); t(b[7:4], q[11:8], q[8:1]); t(q[3:0], r, q[15:8]); end
endmodule
