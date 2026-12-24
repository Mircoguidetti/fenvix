module r4_assign(input clk, input [7:0] a, b, output logic [7:0] y);
 function automatic logic [7:0] f(input logic [7:0] x); f = x; if (x[0]) f = x >> 1; endfunction
 logic [7:0] m [2]; assign m = '{f(a), f(b)}; assign y = m[a[0]];
endmodule
