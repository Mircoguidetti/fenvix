module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={a===8'bx, a!==8'hxx, a[0]===1'bx, a===8'b0000_xxxx}; assign r={1'b0,1'b1,1'b0,1'b0};

endmodule
