module se_width_args(input clk, input signed [3:0] a, input [15:0] w, output logic [15:0] q, output logic signed [7:0] r);
  task automatic t(input signed [7:0] x, output [3:0] y, output signed [15:0] z); y = x; z = x >>> 1; endtask
  always_ff @(posedge clk) begin t(a, q[3:0], q); t(w, r, r); end
endmodule
