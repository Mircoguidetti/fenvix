
module x40(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [3:0] o; always_comb begin o = 0; for (int k = 0; k < 4; k++) begin o[k] = v[k] == a; if (o[k]) break; end end assign q = o; assign r = 0;
endmodule
