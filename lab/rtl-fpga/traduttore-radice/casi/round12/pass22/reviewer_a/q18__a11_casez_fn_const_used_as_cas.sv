// a11 casez fn const used as case item, index, replication
module t(input [7:0] a, output logic [15:0] g, h); function automatic int f(input [3:0] m); casez (m) 4'b1???: f = 1; 4'b01??: f = 2; default: f = 5; endcase endfunction assign g = {{f(4){a[0]}}, a[f(8) +: 2], a[f(4)]}; assign h = {{2{a[0]}}, a[2:1], a[2]}; endmodule
