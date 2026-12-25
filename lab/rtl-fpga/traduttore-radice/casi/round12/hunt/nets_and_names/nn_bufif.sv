module nn_bufif(input clk, input e, a, b, output q, r); wire w, v; bufif1 (w, a, e); bufif0 (w, b, e); notif1 (v, a, e); notif0 (v, b, e); assign q = w; assign r = v; endmodule
