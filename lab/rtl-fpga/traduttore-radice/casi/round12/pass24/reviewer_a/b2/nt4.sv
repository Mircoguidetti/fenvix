module nt4(input clk, input [7:0] d, output logic [7:0] q, output [4:0] w);
localparam logic [7:0] M [4] = '{8'd1, 8'd3, 8'd7, 8'd2};
function automatic int mx(input int n); mx = 0; for (int i = 0; i < n; i++) begin if (M[i] > mx) mx = M[i]; end endfunction
localparam W = mx(4);
logic [W-1:0] r; always_ff @(posedge clk) r <= d; assign q = r; assign w = W;
endmodule
