// past_c write past end
module t(input [7:0] a, output [31:0] g, h); function automatic logic [31:0] f(input logic [31:0] x); logic [5:0] v; v = 0; for (int i = 0; i < 10; i++) v[i] = 1; return v; endfunction localparam logic [31:0] P = f(7); assign g = P; assign h = 6'h3f; endmodule
