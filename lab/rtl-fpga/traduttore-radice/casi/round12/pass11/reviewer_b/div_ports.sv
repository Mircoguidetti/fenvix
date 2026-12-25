module dv(input logic [7:0] a, b, output logic [7:0] q); assign q = a / b; endmodule
module t(input logic clk, input logic [7:0] x, output logic [7:0] y, z, output logic [7:0] w);
 dv u(.a(x), .b(x), .q(y));
 wire [7:0] c = x; assign z = x / c;
 function automatic [7:0] f(input [7:0] a, b); f = a / b; endfunction
 always_ff @(posedge clk) w <= f(x,x);
endmodule
