
module x28(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
typedef logic [3:0][7:0] vt; function automatic vt rot(vt x, logic [1:0] n); for (int k = 0; k < 4; k++) rot[k] = x[(k + n) % 4]; endfunction vt z; always_ff @(posedge clk) z <= rot(v, i); assign r = z; assign q = rot(z, j)[1];
endmodule
