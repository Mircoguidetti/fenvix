module t21(input clk, input [7:0] a, output logic [7:0] y); logic [3:0] p; logic [3:0] q; always_comb {>>{p,q}} = {<<4{a}}; assign y={q,p}; endmodule
