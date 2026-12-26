// pk1s typedef used before shadow
module t(input [7:0] a, output logic [7:0] g, h); typedef logic [3:0] w_t; if (1) begin : b w_t x; typedef logic [5:0] w_t; assign x = a; assign g = x; end assign h = a[3:0]; endmodule
