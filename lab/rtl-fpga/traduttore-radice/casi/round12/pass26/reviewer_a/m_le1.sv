package p; let mx(x, y = 3) = x > y ? x : y; let w = 8'd200 + 8'd100; endpackage
module sub #(parameter logic [15:0] P = 1)(output [15:0] y); assign y = P; endmodule
module le1(input clk, input [7:0] a, output logic [7:0] q, output [15:0] y, z); logic [7:0] mx, w [2]; always_comb mx = a + 1; for (genvar g = 0; g < 2; g++) always_ff @(posedge clk) w[g] <= mx + 8'(g); always_ff @(posedge clk) begin q <= w[a[0]]; end
 sub u(y); defparam u.P = 16'd5; function automatic int f(int mx); f = mx * 2; endfunction localparam int K = f(4); sub #(.P(K)) v(z); endmodule
