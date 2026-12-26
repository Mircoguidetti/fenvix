module f_one_sva(input clk, input bit [2:0] n, r, input signed [7:0] s, input [7:0] a, input [15:0] z, output logic [7:0] q); localparam W = 1; logic nc; logic signed [1:0][7:0] v; assign v = z; logic [1:0][7:0] vv; assign vv = z; initial q = 5;
cover property (@(posedge clk) ((a ^ {8{W'('1)}}) == 0)); assert property (@(posedge clk) disable iff (a[0]) ((a ^ {8{W'('1)}}) == 0)) else q <= q + 1;
endmodule
