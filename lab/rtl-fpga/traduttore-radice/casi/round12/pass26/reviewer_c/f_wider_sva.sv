module f_wider_sva(input clk, input bit [2:0] n, r, input signed [7:0] s, input [7:0] a, input [15:0] z, output logic [7:0] q); localparam W = 1; logic nc; logic signed [1:0][7:0] v; assign v = z; logic [1:0][7:0] vv; assign vv = z; initial q = 5;
cover property (@(posedge clk) ((n + 3'd1) inside {3'd0, 20})); assert property (@(posedge clk) disable iff (a[0]) ((n + 3'd1) inside {3'd0, 20})) else q <= q + 1;
endmodule
