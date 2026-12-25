module t(input signed [3:0] s, output logic o, p);
 assign o = s ==? 8'b0000_1???; assign p = s ==? 8'hff;
endmodule
