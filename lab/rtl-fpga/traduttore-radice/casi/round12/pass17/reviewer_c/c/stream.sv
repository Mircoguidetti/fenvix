module t(input [11:0] a, output logic [11:0] o, p, output logic [15:0] q); assign o = {<<8{a}}; assign p = {<<5{a}}; assign q = {<<8{a}}; endmodule
