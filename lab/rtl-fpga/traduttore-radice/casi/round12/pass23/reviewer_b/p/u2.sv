module module_none #(parameter N=1)(); endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam A=3; module_none #(.N(1)) z(); if(1) begin: G assign y=A; enum logic [2:0] {A=7,B=1} zz; assign zz=B; end assign r=3;

endmodule
