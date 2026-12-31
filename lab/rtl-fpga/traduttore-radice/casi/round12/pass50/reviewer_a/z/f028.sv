module t(input clk, input [7:0] a, output logic [7:0] y);
 localparam logic [3:0] T [2][2] = '{'{1,2},'{3,4}}; assign y = T[a[0]][a[1]];
endmodule
