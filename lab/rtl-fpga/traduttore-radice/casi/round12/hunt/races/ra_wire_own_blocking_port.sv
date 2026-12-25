module rw(input clk, input [7:0] a, w, output logic [7:0] x, q); always @(posedge clk) begin x = a; q <= w; end endmodule
module ra_wire_own_blocking_port(input clk, input [7:0] a, output [7:0] q); wire [7:0] x; rw u(clk, a, x ^ 8'h0f, x, q); endmodule
