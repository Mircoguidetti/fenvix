module nt1(input clk, input [7:0] d, output logic [7:0] q, output [4:0] w);
function automatic int cnt(input logic [7:0] x); cnt = 0; for (int i = 0; i < 8; i++) begin if (!x[i]) continue; cnt = cnt + 1; end endfunction
localparam W = cnt(8'hf3);
logic [W-1:0] r; always_ff @(posedge clk) r <= d; assign q = r; assign w = W;
endmodule
