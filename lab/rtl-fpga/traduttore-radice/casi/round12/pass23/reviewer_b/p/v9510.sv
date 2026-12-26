module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [63:0] s={i,56'd0,a[4:0]}; assign y=8'($signed(w)>>>s); wire [7:0] t=$signed(w)>>>s; assign r=i!=0?{8{w[31]}}:8'($signed(w)>>>a[4:0]);

endmodule
