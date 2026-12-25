module cc2_s(input [3:0] i, output [3:0] o); assign o = i + 1; endmodule
module cc2(input clk, input [7:0] a, output logic [7:0] q);
 wire [3:0] w, z; cc2_s u(.i(4'd3), .o(w)); cc2_s v(.i(a[3:0]), .o(z)); always_ff @(posedge clk) q <= w ^ z;
endmodule
