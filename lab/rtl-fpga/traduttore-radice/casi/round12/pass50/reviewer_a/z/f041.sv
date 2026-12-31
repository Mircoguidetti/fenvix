module t(input clk, input [7:0] a, output logic [7:0] y);
 shortint s; longint l; assign s = shortint'(signed'(a)); assign l = s * 100000; assign y = l[20:13];
endmodule
