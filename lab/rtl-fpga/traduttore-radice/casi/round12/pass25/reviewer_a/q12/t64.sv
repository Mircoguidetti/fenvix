
module t64(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q; logic [7:0] mm [8][2]; logic [1:0] w; always_ff @(posedge clk) begin if (c) for (int k = 0; k < 2; k++) if (i[k]) mm[n][k] <= a[8*k +: 8]; w <= {mm[n][1] == s, mm[n][0] == s}; q <= {mm[n][1], mm[n][0]}; end assign y = q ^ w; assign e = q ^ w;
endmodule
