// a9 casez in initial / decl init
module t(input clk, input [7:0] a, output logic [15:0] g, h); function automatic [7:0] f(input [3:0] m); casez (m) 4'b1???: f = 1; 4'b01??: f = 2; default: f = 5; endcase endfunction logic [15:0] x = f(4'b0110); always_ff @(posedge clk) if (a[0]) x <= a; assign g = x; logic [15:0] y = 2; always_ff @(posedge clk) if (a[0]) y <= a; assign h = y; endmodule
