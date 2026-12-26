// a10 casez fn const in array pattern param
module t(input [7:0] a, output logic [15:0] g, h); function automatic [7:0] f(input [3:0] m); casez (m) 4'b1???: f = 1; 4'b01??: f = 2; default: f = 5; endcase endfunction localparam logic [7:0] T [2] = '{f(8), f(4)}; assign g = T[a[0]]; assign h = a[0] ? 2 : 1; endmodule
