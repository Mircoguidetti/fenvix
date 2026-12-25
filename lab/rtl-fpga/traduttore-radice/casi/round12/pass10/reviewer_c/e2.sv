module e2(input clk, input [7:0] a, output logic [7:0] y, output [7:0] v, output [7:0] u);
 logic [7:0] m [4]; logic [1:0] i; 
 always_ff @(posedge clk) begin i <= i + 1; m[i] <= a & 8'h3; end
 always_ff @(posedge clk) y <= m[a[1:0]] / m[a[1:0]];
 function automatic [7:0] f(input [7:0] p, q); return p / q; endfunction
 assign v = f(a, a); wire [7:0] b = a; assign u = a / b;
endmodule
