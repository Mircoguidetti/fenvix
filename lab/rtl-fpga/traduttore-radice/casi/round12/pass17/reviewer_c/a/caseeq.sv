module t(input signed [3:0] s, output logic o, p);
 assign o = s === 8'h0f; assign p = s == 8'h0f;
endmodule
