//C clk=2
int unsigned total; logic [7:0] shared = 8'h11; function automatic logic [7:0] gf(input logic [7:0] x); return x ^ 8'h0f; endfunction
package cnt; logic [7:0] g = 3; function void bump(); g = g + 1; endfunction endpackage
module glob(input clk, input [7:0] a, output logic [7:0] q, output [7:0] y, z); always_ff @(posedge clk) begin shared <= shared + gf(a); q <= shared; end assign y = shared; assign z = $unit::gf(cnt::g); always_ff @(posedge clk) cnt::g <= cnt::g + a; endmodule
