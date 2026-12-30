module gv(input clk, input [5:0] n, input d, output logic [7:0] m, k);
 for (genvar g = 4; g < 5; g++) begin : gg logic [7:0] mm; always_ff @(posedge clk) mm[g'(n)] <= d; assign m = mm; end
 for (genvar g = 4; g < 5; g++) begin : hh localparam W = g; logic [7:0] mm; always_ff @(posedge clk)
   mm[W'(n)] <= d; assign k = mm; end
endmodule
