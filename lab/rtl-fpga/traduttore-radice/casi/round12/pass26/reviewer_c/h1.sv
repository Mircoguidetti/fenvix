module h1c(input clk, input [7:0] a); logic [7:0] x = 5, z; logic [7:0] k; always_ff @(posedge clk) z <= x + a; function automatic logic [7:0] f(input logic [7:0] p); return p + z; endfunction task t(input logic [7:0] p); k <= p ^ z; endtask endmodule
module h1(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
h1c u(clk, a); always_ff @(posedge clk) u.x <= b; always_ff @(posedge clk) begin q <= u.f(a); u.t(b); end assign r = u.z, s = u.k; initial u.z = 8'h77;
endmodule
