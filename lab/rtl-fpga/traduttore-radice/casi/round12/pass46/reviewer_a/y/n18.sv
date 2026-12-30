module n18(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 task automatic tk(input logic [7:0] x, output logic [7:0] y, inout logic [15:0] z); y = x + 1; z = z + y; endtask logic [7:0] y; always_ff @(posedge clk) begin automatic logic [15:0] z = q; tk(a, y, z); q <= z; o <= y; end
endmodule
