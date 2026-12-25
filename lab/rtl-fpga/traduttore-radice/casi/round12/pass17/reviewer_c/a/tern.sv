module t(input signed [3:0] s, input c, output logic [7:0] o, p);
 assign o = c ? s : 8'h01; assign p = c ? s : 8'sh01;
endmodule
