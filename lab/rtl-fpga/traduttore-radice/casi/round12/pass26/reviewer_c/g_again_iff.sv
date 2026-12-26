module g_again_iff(input clk, input signed [7:0] s, input [7:0] a, output logic [7:0] q, w); localparam W = 1;
always_ff @(posedge clk iff ((16'(s >>> 2) + 16'd0) == 16'hfffe)) q <= q + 1;
always_ff @(posedge clk iff (s >= -8 && s < -4)) w <= w + 1;
endmodule
