module cc3_s(input [3:0] i, output [3:0] o, output e); assign o = i + 1; assign e = 0; endmodule
module cc3(input clk, input [7:0] a, output logic [7:0] q);
 wire [3:0] w; wire e = 1'b0; cc3_s u(.i(a[3:0]), .o(w), .e(e)); always_ff @(posedge clk) q <= w ^ {4{e}};
endmodule
