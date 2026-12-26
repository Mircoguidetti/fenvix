// a8 declaration initial via function
module t(input clk, input [7:0] a, output logic [15:0] g, h); function automatic logic [15:0] f(input logic [7:0] u, input logic signed [7:0] s); return u + s ** 2; endfunction logic [15:0] x = f(1, -3); logic [15:0] y = 64010; always_ff @(posedge clk) if (a[0]) begin x <= a; y <= a; end assign g = x; assign h = y; endmodule
